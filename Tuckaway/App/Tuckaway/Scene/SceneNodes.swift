import SpriteKit
import TuckawayCore

/// Texture cache (SpriteKit also caches, but this keeps lookups cheap in hot paths).
@MainActor
enum Tex {
    private static var cache: [String: SKTexture] = [:]
    static func get(_ name: String) -> SKTexture {
        if let t = cache[name] { return t }
        let t = SKTexture(imageNamed: name)
        cache[name] = t
        return t
    }
    static func object(_ kind: String) -> SKTexture { get("obj_\(kind)") }
}

/// One object on the field: a sprite plus a soft drop shadow, optional grime.
@MainActor
final class PieceNode: SKNode {
    let index: Int
    let kind: String
    let sprite: SKSpriteNode
    let shadow: SKSpriteNode
    private var grimeNode: SKCropNode?
    var baseSize: CGSize
    var homePosition: CGPoint = .zero
    var homeZ: CGFloat = 0

    init(index: Int, kind: String, size: CGSize) {
        self.index = index
        self.kind = kind
        self.baseSize = size
        let tex = Tex.object(kind)
        sprite = SKSpriteNode(texture: tex, size: size)
        shadow = SKSpriteNode(texture: tex, size: size)
        shadow.color = .black
        shadow.colorBlendFactor = 1
        shadow.alpha = 0.22
        shadow.position = CGPoint(x: size.width * 0.04, y: -size.height * 0.06)
        shadow.zPosition = -0.5
        super.init()
        addChild(shadow)
        addChild(sprite)
        isAccessibilityElement = false
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    /// Blocked items are shaded so it is always clear what can be taken.
    func setAvailable(_ available: Bool, animated: Bool) {
        let factor: CGFloat = available ? 0 : 0.38
        let color = SKColor(red: 0.30, green: 0.26, blue: 0.24, alpha: 1)
        sprite.color = color
        if animated {
            sprite.run(.colorize(with: color, colorBlendFactor: factor, duration: 0.18))
        } else {
            sprite.colorBlendFactor = factor
        }
    }

    func setGrime(_ grimy: Bool) {
        if grimy, grimeNode == nil {
            let crop = SKCropNode()
            let mask = SKSpriteNode(texture: sprite.texture, size: baseSize)
            crop.maskNode = mask
            let dirt = SKSpriteNode(imageNamed: "grime_overlay")
            dirt.size = baseSize
            dirt.alpha = 0.95
            crop.addChild(dirt)
            crop.zPosition = 0.5
            addChild(crop)
            grimeNode = crop
        } else if !grimy, let g = grimeNode {
            grimeNode = nil
            g.run(.sequence([.fadeOut(withDuration: 0.35), .removeFromParent()]))
        }
    }

    func setShadowLift(_ lifted: Bool) {
        let offset = lifted ? CGPoint(x: baseSize.width * 0.10, y: -baseSize.height * 0.16) : CGPoint(x: baseSize.width * 0.04, y: -baseSize.height * 0.06)
        shadow.run(.group([.move(to: offset, duration: 0.12), .fadeAlpha(to: lifted ? 0.16 : 0.22, duration: 0.12)]))
    }
}

/// A container on the shelf: back layer, items, front layer, request label and fill dots.
@MainActor
final class ContainerNode: SKNode {
    let specIndex: Int
    let spec: ContainerSpec
    let size: CGSize
    private let back: SKSpriteNode
    private let front: SKSpriteNode
    private var dots: [SKShapeNode] = []
    private let glow: SKShapeNode
    private(set) var items: [SKNode] = []
    private var nameLabel: SKLabelNode?
    /// Items currently flying in; keeps simultaneous arrivals from sharing a spot.
    private var reserved = 0

    init(specIndex: Int, spec: ContainerSpec, size: CGSize, environment: String, showName: Bool, pattern: Int?) {
        self.specIndex = specIndex
        self.spec = spec
        self.size = size
        back = SKSpriteNode(texture: Tex.get("container_\(spec.style.rawValue)_back"), size: size)
        front = SKSpriteNode(texture: Tex.get("container_\(spec.style.rawValue)_front"), size: size)
        glow = SKShapeNode(rectOf: CGSize(width: size.width * 1.02, height: size.height * 0.86), cornerRadius: size.width * 0.12)
        super.init()
        glow.strokeColor = SKColor(red: 1, green: 0.85, blue: 0.35, alpha: 1)
        glow.lineWidth = 4
        glow.glowWidth = 6
        glow.fillColor = .clear
        glow.alpha = 0
        glow.position = CGPoint(x: 0, y: -size.height * 0.04)
        back.zPosition = 0
        front.zPosition = 2
        addChild(glow)
        addChild(back)
        addChild(front)
        addLabel(environment: environment)
        addDots()
        if let pattern { addPattern(pattern) }
        if showName { addName() }
        isAccessibilityElement = true
        accessibilityLabel = L10n.rule(spec.rule, capacity: spec.capacity)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    /// Centre of the request plate on the front (360x300 art: plate centred at (180, 242)).
    private var platePosition: CGPoint { CGPoint(x: 0, y: size.height * (150 - 242) / 300) }
    private var plateSize: CGSize { CGSize(width: size.width * 100 / 360, height: size.height * 56 / 300) }

    private func addLabel(environment: String) {
        let plate = platePosition
        let s = min(plateSize.width, plateSize.height) * 1.15
        switch spec.rule {
        case .kind(let k):
            let icon = SKSpriteNode(texture: Tex.object(k), size: CGSize(width: s, height: s))
            icon.position = plate
            icon.zPosition = 3
            addChild(icon)
        case .category(let c):
            let env = Catalog.shared.environment(environment)
            let example = env?.kinds.first { Catalog.shared.kind($0)?.category == c } ?? Catalog.shared.kinds.first { $0.category == c }?.id ?? ""
            let icon = SKSpriteNode(texture: Tex.object(example), size: CGSize(width: s * 0.9, height: s * 0.9))
            icon.position = CGPoint(x: plate.x - plateSize.width * 0.18, y: plate.y)
            icon.zPosition = 3
            addChild(icon)
            let any = SKLabelNode(text: String(localized: "Any"))
            any.fontName = "AvenirNext-Heavy"
            any.fontSize = plateSize.height * 0.42
            any.fontColor = SKColor(red: 0.35, green: 0.25, blue: 0.18, alpha: 1)
            any.verticalAlignmentMode = .center
            any.position = CGPoint(x: plate.x + plateSize.width * 0.22, y: plate.y)
            any.zPosition = 3
            addChild(any)
        case .material(let m):
            let badge = SKSpriteNode(texture: Tex.get("material_\(m)"), size: CGSize(width: s * 0.85, height: s * 0.85))
            badge.position = plate
            badge.zPosition = 3
            addChild(badge)
        case .set(let cats):
            let env = Catalog.shared.environment(environment)
            for (i, c) in cats.enumerated() {
                let example = env?.kinds.first { Catalog.shared.kind($0)?.category == c } ?? Catalog.shared.kinds.first { $0.category == c }?.id ?? ""
                let icon = SKSpriteNode(texture: Tex.object(example), size: CGSize(width: s * 0.62, height: s * 0.62))
                icon.position = CGPoint(x: plate.x + (CGFloat(i) - CGFloat(cats.count - 1) / 2) * plateSize.width * 0.36, y: plate.y)
                icon.zPosition = 3
                addChild(icon)
            }
        }
    }

    private func addDots() {
        let r = size.width * 0.028
        for i in 0..<spec.capacity {
            let d = SKShapeNode(circleOfRadius: r)
            d.fillColor = SKColor(white: 1, alpha: 0.75)
            d.strokeColor = SKColor(red: 0.35, green: 0.25, blue: 0.18, alpha: 0.8)
            d.lineWidth = 1.5
            d.position = CGPoint(x: (CGFloat(i) - CGFloat(spec.capacity - 1) / 2) * r * 3, y: -size.height * 0.47)
            d.zPosition = 4
            addChild(d)
            dots.append(d)
        }
    }

    /// Colour-independent pattern so containers can be told apart without colour.
    private func addPattern(_ n: Int) {
        let marks = ["●", "▲", "■", "◆", "★"]
        let l = SKLabelNode(text: marks[n % marks.count])
        l.fontSize = size.height * 0.13
        l.fontColor = SKColor(red: 0.35, green: 0.25, blue: 0.18, alpha: 0.85)
        l.position = CGPoint(x: size.width * 0.38, y: size.height * 0.30)
        l.zPosition = 4
        addChild(l)
    }

    private func addName() {
        let l = SKLabelNode(text: L10n.rule(spec.rule, capacity: spec.capacity))
        l.fontName = "AvenirNext-DemiBold"
        l.fontSize = max(10, size.height * 0.11)
        l.fontColor = SKColor(red: 0.30, green: 0.22, blue: 0.16, alpha: 1)
        l.position = CGPoint(x: 0, y: -size.height * 0.62)
        l.zPosition = 4
        addChild(l)
        nameLabel = l
    }

    /// Where the n-th item rests inside the container (in this node's coordinates).
    func itemPosition(_ n: Int) -> CGPoint {
        let cap = max(1, spec.capacity)
        let spread = size.width * 0.56
        let x = cap == 1 ? 0 : -spread / 2 + spread * CGFloat(n) / CGFloat(cap - 1)
        let y = size.height * 0.02 + CGFloat(n % 2) * size.height * 0.05
        return CGPoint(x: x, y: y)
    }

    var itemSize: CGSize { CGSize(width: size.width * 0.40, height: size.width * 0.40) }

    /// Claims the next free resting spot for an item that is about to fly in.
    func reserveSpot() -> CGPoint {
        let p = itemPosition(items.count + reserved)
        reserved += 1
        return p
    }

    func receive(_ node: SKNode, animated: Bool) {
        if reserved > 0 { reserved -= 1 }
        let n = items.count
        items.append(node)
        node.move(toParent: self)
        node.zPosition = 1 + CGFloat(n) * 0.01
        let target = itemPosition(n)
        if animated {
            node.run(.group([.move(to: target, duration: 0.10), .scale(to: 1, duration: 0.10)]))
            run(.sequence([.scaleX(to: 1.06, y: 0.94, duration: 0.07), .scale(to: 1, duration: 0.16)]))
        } else {
            node.position = target
        }
        refreshDots()
    }

    func refreshDots() {
        for (i, d) in dots.enumerated() {
            d.fillColor = i < items.count ? SKColor(red: 0.98, green: 0.72, blue: 0.25, alpha: 1) : SKColor(white: 1, alpha: 0.75)
        }
    }

    func setHighlighted(_ on: Bool) {
        glow.removeAllActions()
        glow.run(.fadeAlpha(to: on ? 1 : 0, duration: 0.12))
    }

    /// Hit area in the parent's coordinate space, generous for easy drag targets.
    var dropFrame: CGRect {
        CGRect(x: position.x - size.width * 0.62, y: position.y - size.height * 0.65, width: size.width * 1.24, height: size.height * 1.3)
    }
}
