import SpriteKit
import UIKit
import TuckawayCore

/// Callbacks from the scene to SwiftUI (messages, finish, haptics/audio go through AppModel).
@MainActor
protocol GameSceneHost: AnyObject {
    func sceneDidFinish(_ outcome: Outcome)
    func sceneMessage(_ text: String)
    func sceneSnapshotReady(before: UIImage)
}

/// Screen layout derived from the scene size and the room backdrop.
struct SceneLayout {
    var size: CGSize = .zero
    var backdropCenter: CGPoint = .zero
    var backdropSize: CGSize = .zero
    var shelfLineY: CGFloat = 0
    var containerSize: CGSize = .zero
    var slotCenters: [CGPoint] = []
    var nextUpCenter: CGPoint = .zero
    var fieldRect: CGRect = .zero
    var trayRect: CGRect = .zero
    var trayCells: [CGPoint] = []
    var trayCellSize: CGFloat = 0

    var unit: CGFloat { fieldRect.width / 1000 }

    /// Level units (x right, y down, 0...1000) to scene coordinates (y up).
    func point(_ x: Int, _ y: Int) -> CGPoint {
        CGPoint(x: fieldRect.minX + CGFloat(x) * unit, y: fieldRect.maxY - CGFloat(y) * unit)
    }

    static func make(size: CGSize, safeTop: CGFloat, safeBottom: CGFloat, backdropAspect: CGFloat,
                     slots: Int, showNextUp: Bool, trayCells: Int) -> SceneLayout {
        var l = SceneLayout()
        l.size = size
        let W = size.width, H = size.height
        let topInset = safeTop + 62
        let bottomBar = safeBottom + 78
        let trayH = min(80, max(58, W * 0.17))
        // Backdrop: aspect-fill, then slide vertically so its painted shelf sits under the HUD.
        var bw = W, bh = W / backdropAspect
        if bh < H { bh = H; bw = H * backdropAspect }
        let containerH = min(W * 0.27, 150)
        let desired = topInset + containerH + 2
        let offset = min(0, max(H - bh, desired - 0.335 * bh))
        let shelfFromTop = offset + 0.335 * bh
        l.backdropSize = CGSize(width: bw, height: bh)
        l.backdropCenter = CGPoint(x: W / 2, y: H - (offset + bh / 2))
        l.shelfLineY = H - shelfFromTop
        // Containers
        let nextW: CGFloat = showNextUp ? min(64, W * 0.15) : 0
        let avail = W - 24 - nextW
        let cw = min(avail / CGFloat(max(1, slots)) - 8, containerH * 1.2, 190)
        l.containerSize = CGSize(width: cw, height: cw * 300 / 360)
        let spacing = avail / CGFloat(max(1, slots))
        l.slotCenters = (0..<slots).map { i in
            CGPoint(x: 12 + spacing * (CGFloat(i) + 0.5), y: l.shelfLineY + l.containerSize.height * 0.40)
        }
        l.nextUpCenter = CGPoint(x: W - 12 - nextW / 2, y: l.shelfLineY + l.containerSize.height * 0.35)
        // Tray
        l.trayRect = CGRect(x: 10, y: bottomBar + 4, width: W - 20, height: trayH)
        let n = max(1, trayCells)
        let cell = min((l.trayRect.width - 16) / CGFloat(n), trayH - 12)
        l.trayCellSize = cell
        let total = cell * CGFloat(n)
        l.trayCells = (0..<n).map { i in
            CGPoint(x: l.trayRect.midX - total / 2 + cell * (CGFloat(i) + 0.5), y: l.trayRect.midY)
        }
        // Field: largest square between the shelf and the tray.
        let fieldTop = l.shelfLineY - 10
        let fieldBottom = l.trayRect.maxY + 8
        let side = max(120, min(W - 12, fieldTop - fieldBottom))
        l.fieldRect = CGRect(x: (W - side) / 2, y: fieldBottom + (fieldTop - fieldBottom - side) / 2, width: side, height: side)
        return l
    }
}

@MainActor
final class GameScene: SKScene {
    weak var host: GameSceneHost?
    let context: GameContext
    unowned let app: AppModel
    var session: GameSession { context.session }
    var safeTop: CGFloat = 47 { didSet { if oldValue != safeTop { relayout() } } }
    var safeBottom: CGFloat = 34 { didSet { if oldValue != safeBottom { relayout() } } }

    private var layout = SceneLayout()
    private let backdrop: SKSpriteNode
    private let dim = SKSpriteNode(color: SKColor(red: 0.20, green: 0.16, blue: 0.14, alpha: 1), size: .zero)
    private let fieldLayer = SKNode()
    private let shelfLayer = SKNode()
    private let trayLayer = SKNode()
    private let fxLayer = SKNode()
    private var pieces: [Int: PieceNode] = [:]
    private var furniture: [Int: SKSpriteNode] = [:]
    private var stainNodes: [Int: SKSpriteNode] = [:]
    private var containers: [Int: ContainerNode] = [:]     // by spec index
    /// The shelf as the scene currently shows it (slot -> spec), advanced event by event.
    private var slotSpecs: [Int?] = []
    private var nextUpNode = SKNode()
    private var trayBackground: SKShapeNode?
    private var trayCount = SKLabelNode()
    private var hintRing: SKShapeNode?
    private var finished = false

    // Input state
    private var pressed: PieceNode?
    private var pressStart: CGPoint = .zero
    private var dragOffset: CGPoint = .zero
    private var dragging = false
    private var peeking = false
    private var highlighted: Set<Int> = []

    private var reduceMotion: Bool { app.reduceMotion }
    private var flight: TimeInterval { reduceMotion ? 0.16 : 0.30 }

    init(context: GameContext, app: AppModel, size: CGSize) {
        self.context = context
        self.app = app
        backdrop = SKSpriteNode(imageNamed: "room_\(context.environment)")
        super.init(size: size)
        scaleMode = .resizeFill
        backgroundColor = SKColor(red: 0.98, green: 0.92, blue: 0.85, alpha: 1)
        backdrop.zPosition = -10
        dim.zPosition = -9
        dim.blendMode = .alpha
        fieldLayer.zPosition = 10
        shelfLayer.zPosition = 20
        trayLayer.zPosition = 30
        fxLayer.zPosition = 50
        addChild(backdrop)
        addChild(dim)
        addChild(fieldLayer)
        addChild(shelfLayer)
        addChild(trayLayer)
        addChild(fxLayer)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func didMove(to view: SKView) {
        view.isMultipleTouchEnabled = false
        let kinds = Set(session.level.pieces.map { $0.kind })
        SKTexture.preload(kinds.map { Tex.object($0) }) { }
        relayout()
        if !reduceMotion { playIntro() }
        run(.wait(forDuration: reduceMotion ? 0.2 : 0.9)) { [weak self] in self?.captureBefore() }
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        relayout()
    }

    // MARK: - Building

    private var trayCellCount: Int {
        let cap = session.trayCapacity
        return cap >= Level.unlimitedTray ? 7 : cap
    }

    func relayout() {
        guard size.width > 10 else { return }
        let tex = backdrop.texture?.size() ?? CGSize(width: 1179, height: 2556)
        layout = SceneLayout.make(size: size, safeTop: safeTop, safeBottom: safeBottom,
                                  backdropAspect: tex.width / max(1, tex.height), slots: session.level.activeSlots,
                                  showNextUp: session.level.containers.count > session.level.activeSlots, trayCells: trayCellCount)
        backdrop.size = layout.backdropSize
        backdrop.position = layout.backdropCenter
        dim.size = size
        dim.position = CGPoint(x: size.width / 2, y: size.height / 2)
        rebuild()
    }

    /// Rebuilds every node from the current game state (used on layout, undo, restart, restore).
    func rebuild() {
        fieldLayer.removeAllChildren()
        shelfLayer.removeAllChildren()
        trayLayer.removeAllChildren()
        fxLayer.removeAllChildren()
        pieces.removeAll(); furniture.removeAll(); stainNodes.removeAll(); containers.removeAll()
        hintRing = nil
        let level = session.level
        let state = session.state
        let u = layout.unit

        for (i, c) in level.compartments.enumerated() {
            let open = state.isOpened(i)
            let node = SKSpriteNode(texture: Tex.get("furniture_\(c.style.rawValue)_\(open ? "open" : "closed")"),
                                    size: CGSize(width: CGFloat(c.w) * u * 1.08, height: CGFloat(c.h) * u * 1.15))
            node.position = layout.point(c.x, c.y)
            node.zPosition = 1
            node.name = "compartment"
            fieldLayer.addChild(node)
            furniture[i] = node
        }
        for (i, st) in level.stains.enumerated() where !state.isScrubbed(i) {
            let node = SKSpriteNode(texture: Tex.get("stain_\(1 + i % 3)"), size: CGSize(width: CGFloat(st.r) * 2.6 * u, height: CGFloat(st.r) * 2.6 * u))
            node.position = layout.point(st.x, st.y)
            node.zPosition = 0.5
            fieldLayer.addChild(node)
            stainNodes[i] = node
        }
        for (i, p) in level.pieces.enumerated() where !state.isRemoved(i) {
            let node = makePiece(i, p)
            fieldLayer.addChild(node)
        }
        // Containers on the shelf, with their current contents.
        slotSpecs = state.slots.map { $0?.spec }
        for (slot, s) in state.slots.enumerated() {
            guard let s else { continue }
            let node = makeContainer(spec: s.spec, slot: slot)
            shelfLayer.addChild(node)
            for p in s.filled {
                let item = SKSpriteNode(texture: Tex.object(level.pieces[p].kind), size: node.itemSize)
                node.receive(item, animated: false)
            }
        }
        buildNextUp()
        buildTray()
        refreshAvailability(animated: false)
        updateGlow(animated: false)
    }

    private func makePiece(_ i: Int, _ p: Piece) -> PieceNode {
        let info = Catalog.shared.kind(p.kind)
        let side = CGFloat(info?.radius ?? 58) * 2.5 * layout.unit
        let node = PieceNode(index: i, kind: p.kind, size: CGSize(width: side, height: side))
        node.position = layout.point(p.x, p.y)
        node.zRotation = -CGFloat(p.rotation) * .pi / 180
        node.zPosition = p.compartment >= 0 ? 2 + CGFloat(p.layer) * 0.001 : 10 + CGFloat(p.layer) * 0.01
        node.homePosition = node.position
        node.homeZ = node.zPosition
        node.setGrime(p.grime > 0 && !session.state.isWiped(i))
        if p.compartment >= 0 && !session.state.isOpened(p.compartment) { node.alpha = 0 }
        pieces[i] = node
        return node
    }

    private func makeContainer(spec: Int, slot: Int) -> ContainerNode {
        let s = session.level.containers[spec]
        let node = ContainerNode(specIndex: spec, spec: s, size: layout.containerSize, environment: context.environment,
                                 showName: app.save.settings.showNames, pattern: app.save.settings.patternsForColor ? spec : nil)
        node.position = layout.slotCenters[min(slot, layout.slotCenters.count - 1)]
        containers[spec] = node
        return node
    }

    private func buildNextUp() {
        nextUpNode.removeFromParent()
        nextUpNode = SKNode()
        let upcoming = Array(session.state.nextSpec..<min(session.level.containers.count, session.state.nextSpec + 2))
        guard session.level.containers.count > session.level.activeSlots else { return }
        let bg = SKShapeNode(rectOf: CGSize(width: min(64, size.width * 0.15), height: layout.containerSize.height * 1.05), cornerRadius: 14)
        bg.fillColor = SKColor(white: 1, alpha: 0.55)
        bg.strokeColor = SKColor(red: 0.4, green: 0.3, blue: 0.22, alpha: 0.25)
        nextUpNode.addChild(bg)
        let title = SKLabelNode(text: String(localized: "Next"))
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 11
        title.fontColor = SKColor(red: 0.35, green: 0.25, blue: 0.18, alpha: 1)
        title.position = CGPoint(x: 0, y: layout.containerSize.height * 0.36)
        nextUpNode.addChild(title)
        for (k, spec) in upcoming.enumerated() {
            let icon = miniIcon(for: session.level.containers[spec].rule)
            icon.position = CGPoint(x: 0, y: layout.containerSize.height * (0.10 - 0.34 * CGFloat(k)))
            icon.alpha = k == 0 ? 1 : 0.6
            nextUpNode.addChild(icon)
        }
        if upcoming.isEmpty {
            let done = SKLabelNode(text: "✓")
            done.fontSize = 22
            done.fontColor = SKColor(red: 0.36, green: 0.64, blue: 0.42, alpha: 1)
            nextUpNode.addChild(done)
        }
        nextUpNode.position = layout.nextUpCenter
        shelfLayer.addChild(nextUpNode)
    }

    private func miniIcon(for rule: ContainerRule) -> SKNode {
        let s = min(40, size.width * 0.09)
        switch rule {
        case .kind(let k): return SKSpriteNode(texture: Tex.object(k), size: CGSize(width: s, height: s))
        case .material(let m): return SKSpriteNode(texture: Tex.get("material_\(m)"), size: CGSize(width: s * 0.8, height: s * 0.8))
        case .category(let c):
            let ex = Catalog.shared.kinds.first { $0.category == c }?.id ?? ""
            return SKSpriteNode(texture: Tex.object(ex), size: CGSize(width: s, height: s))
        case .set:
            let l = SKLabelNode(text: "1·1·1")
            l.fontName = "AvenirNext-Bold"
            l.fontSize = 13
            l.fontColor = SKColor(red: 0.35, green: 0.25, blue: 0.18, alpha: 1)
            return l
        }
    }

    private func buildTray() {
        let bg = SKShapeNode(rect: layout.trayRect, cornerRadius: 18)
        bg.fillColor = SKColor(red: 0.98, green: 0.94, blue: 0.88, alpha: 0.92)
        bg.strokeColor = SKColor(red: 0.55, green: 0.40, blue: 0.28, alpha: 0.5)
        bg.lineWidth = 2
        trayLayer.addChild(bg)
        trayBackground = bg
        let cap = session.trayCapacity
        for (i, c) in layout.trayCells.enumerated() {
            let cell = SKShapeNode(rectOf: CGSize(width: layout.trayCellSize - 6, height: layout.trayCellSize - 6), cornerRadius: 10)
            cell.fillColor = SKColor(red: 0.93, green: 0.86, blue: 0.76, alpha: 1)
            cell.strokeColor = i >= session.level.trayCapacity && cap < Level.unlimitedTray ? SKColor(red: 0.95, green: 0.7, blue: 0.2, alpha: 1) : .clear
            cell.lineWidth = 2
            cell.position = c
            trayLayer.addChild(cell)
        }
        trayCount = SKLabelNode()
        trayCount.fontName = "AvenirNext-Bold"
        trayCount.fontSize = 12
        trayCount.fontColor = SKColor(red: 0.45, green: 0.33, blue: 0.24, alpha: 1)
        trayCount.position = CGPoint(x: layout.trayRect.maxX - 30, y: layout.trayRect.maxY + 4)
        trayLayer.addChild(trayCount)
        for p in session.state.tray {
            let node = SKSpriteNode(texture: Tex.object(session.level.pieces[p].kind),
                                    size: CGSize(width: layout.trayCellSize * 0.86, height: layout.trayCellSize * 0.86))
            node.name = "tray-\(p)"
            trayLayer.addChild(node)
        }
        layoutTray(animated: false)
    }

    private func trayNode(_ p: Int) -> SKNode? { trayLayer.childNode(withName: "tray-\(p)") }

    private func layoutTray(animated: Bool) {
        let tray = session.state.tray
        let unlimited = session.trayCapacity >= Level.unlimitedTray
        let visible = unlimited ? Array(tray.suffix(layout.trayCells.count)) : tray
        for p in tray {
            guard let node = trayNode(p), node.action(forKey: "fly") == nil else { continue }
            if let idx = visible.firstIndex(of: p), idx < layout.trayCells.count {
                node.isHidden = false
                let target = layout.trayCells[idx]
                if animated { node.run(.move(to: target, duration: 0.18), withKey: "slide") } else { node.position = target }
            } else {
                node.isHidden = true
            }
        }
        let cap = session.trayCapacity
        trayCount.text = unlimited ? (tray.count > layout.trayCells.count ? "+\(tray.count - layout.trayCells.count)" : "")
                                   : "\(tray.count)/\(cap)"
        let nearlyFull = !unlimited && tray.count >= cap - 1
        trayBackground?.strokeColor = nearlyFull ? SKColor(red: 0.90, green: 0.45, blue: 0.30, alpha: 0.9) : SKColor(red: 0.55, green: 0.40, blue: 0.28, alpha: 0.5)
    }

    // MARK: - Availability & glow-up

    private func refreshAvailability(animated: Bool) {
        for (i, node) in pieces {
            node.setAvailable(session.isFree(i), animated: animated)
        }
        for (i, node) in furniture where !session.state.isOpened(i) {
            node.alpha = session.canOpen(i) ? 1 : 0.92
        }
    }

    private func updateGlow(animated: Bool) {
        let target = CGFloat(0.26 * (1 - session.tidyProgress))
        if animated { dim.run(.fadeAlpha(to: target, duration: 0.5)) } else { dim.alpha = target }
    }

    private func playIntro() {
        for node in pieces.values {
            let final = node.position
            node.position = CGPoint(x: final.x, y: final.y + 40)
            node.alpha = node.alpha == 0 ? 0 : 0.0
            let delay = Double.random(in: 0...0.25)
            let visible = !(session.level.pieces[node.index].compartment >= 0 && !session.state.isOpened(session.level.pieces[node.index].compartment))
            node.run(.sequence([.wait(forDuration: delay), .group([.move(to: final, duration: 0.35), .fadeAlpha(to: visible ? 1 : 0, duration: 0.25)])]))
        }
    }

    private func captureBefore() {
        guard let view, let tex = view.texture(from: self) else { return }
        host?.sceneSnapshotReady(before: UIImage(cgImage: tex.cgImage()))
    }

    func snapshot() -> UIImage? {
        guard let view, let tex = view.texture(from: self) else { return nil }
        return UIImage(cgImage: tex.cgImage())
    }

    // MARK: - Input

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !finished, session.outcome == .playing, let t = touches.first else { return }
        let p = t.location(in: self)
        pressStart = p
        dragging = false
        clearHint()
        if let node = hitPiece(at: p) {
            pressed = node
            dragOffset = CGPoint(x: node.position.x - p.x, y: node.position.y - p.y)
            node.removeAction(forKey: "return")
            node.run(.scale(to: 1.12, duration: 0.08))
            node.zPosition = 500
            node.setShadowLift(true)
            app.haptics.select()
            return
        }
        if let c = furniture.first(where: { $0.value.contains(p) && !session.state.isOpened($0.key) })?.key {
            perform(.open(compartment: c))
            return
        }
        if let st = stainNodes.first(where: { $0.value.contains(p) && session.canScrub($0.key) })?.key {
            perform(.scrub(stain: st))
            return
        }
        if layout.fieldRect.contains(p) {
            run(.sequence([.wait(forDuration: 0.45), .run { [weak self] in self?.beginPeek() }]), withKey: "peek")
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first else { return }
        let p = t.location(in: self)
        if hypot(p.x - pressStart.x, p.y - pressStart.y) > 10 { removeAction(forKey: "peek") }
        guard let node = pressed else { return }
        if !dragging && hypot(p.x - pressStart.x, p.y - pressStart.y) > 9 {
            dragging = true
            highlightTargets(for: node.index)
        }
        guard dragging else { return }
        var target = CGPoint(x: p.x + dragOffset.x, y: p.y + dragOffset.y + 24)
        // Magnetic snapping toward an accepting container.
        if let (_, c) = containerUnder(target), highlighted.contains(c.specIndex) {
            target = CGPoint(x: target.x + (c.position.x - target.x) * 0.45, y: target.y + (c.position.y - target.y) * 0.45)
        }
        node.position = target
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        removeAction(forKey: "peek")
        if peeking { endPeek() }
        guard let node = pressed else { return }
        pressed = nil
        clearHighlights()
        if dragging, let t = touches.first {
            let p = t.location(in: self)
            let at = CGPoint(x: p.x + dragOffset.x, y: p.y + dragOffset.y + 24)
            if let (slot, _) = containerUnder(at) {
                if !perform(.collect(piece: node.index, target: .slot(slot)), node: node) { returnHome(node) }
            } else if layout.trayRect.insetBy(dx: -10, dy: -24).contains(at) {
                let r = session.drop(piece: node.index, onSlot: nil)
                if !handle(r, node: node) { returnHome(node) }
            } else {
                returnHome(node)
            }
        } else {
            let r = session.tap(piece: node.index)
            if !handle(r, node: node) { returnHome(node) }
        }
        dragging = false
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        removeAction(forKey: "peek")
        if peeking { endPeek() }
        if let node = pressed { returnHome(node) }
        pressed = nil
        dragging = false
        clearHighlights()
    }

    /// Topmost available piece near the touch, with a generous (>= 44pt) target.
    private func hitPiece(at p: CGPoint) -> PieceNode? {
        var best: PieceNode?
        for (i, node) in pieces where session.isFree(i) && node.alpha > 0.5 {
            let r = max(22, node.baseSize.width * 0.48)
            if hypot(node.position.x - p.x, node.position.y - p.y) <= r {
                if best == nil || node.zPosition > best!.zPosition { best = node }
            }
        }
        return best
    }

    private func containerUnder(_ p: CGPoint) -> (Int, ContainerNode)? {
        for (slot, s) in session.state.slots.enumerated() {
            guard let s, let node = containers[s.spec] else { continue }
            if node.dropFrame.contains(p) { return (slot, node) }
        }
        return nil
    }

    private func highlightTargets(for piece: Int) {
        let slots = session.acceptingSlots(for: piece)
        highlighted = Set(slots.compactMap { session.state.slots[$0]?.spec })
        for spec in highlighted { containers[spec]?.setHighlighted(true) }
    }

    private func clearHighlights() {
        for spec in highlighted { containers[spec]?.setHighlighted(false) }
        highlighted.removeAll()
    }

    private func returnHome(_ node: PieceNode) {
        node.setShadowLift(false)
        node.run(.group([.move(to: node.homePosition, duration: 0.18), .scale(to: 1, duration: 0.18)]), withKey: "return")
        node.zPosition = node.homeZ
    }

    private func beginPeek() {
        peeking = true
        app.haptics.select()
        for (i, node) in pieces {
            let piece = session.level.pieces[i]
            if piece.compartment >= 0 && !session.state.isOpened(piece.compartment) {
                node.run(.fadeAlpha(to: 0.55, duration: 0.15), withKey: "peek")
            } else if !session.isFree(i) {
                node.run(.fadeAlpha(to: 1, duration: 0.15), withKey: "peek")
            } else {
                node.run(.fadeAlpha(to: 0.28, duration: 0.15), withKey: "peek")
            }
        }
        for node in furniture.values { node.run(.fadeAlpha(to: 0.45, duration: 0.15)) }
    }

    private func endPeek() {
        peeking = false
        for (i, node) in pieces {
            let piece = session.level.pieces[i]
            let hidden = piece.compartment >= 0 && !session.state.isOpened(piece.compartment)
            node.run(.fadeAlpha(to: hidden ? 0 : 1, duration: 0.15), withKey: "peek")
        }
        for (i, node) in furniture { node.run(.fadeAlpha(to: session.canOpen(i) || session.state.isOpened(i) ? 1 : 0.92, duration: 0.15)) }
    }

    // MARK: - Applying moves

    @discardableResult
    func perform(_ move: Move, node: PieceNode? = nil) -> Bool {
        handle(session.perform(move), node: node)
    }

    /// Animates the result of a move. Returns false if the move was refused.
    @discardableResult
    func handle(_ result: TapResult, node: PieceNode?) -> Bool {
        switch result {
        case .applied(let events):
            animate(events)
            return true
        case .refused(let error):
            app.haptics.refuse()
            app.audio.play("refuse", volume: 0.7)
            if let node { node.run(.sequence([.moveBy(x: -6, y: 0, duration: 0.04), .moveBy(x: 12, y: 0, duration: 0.06), .moveBy(x: -6, y: 0, duration: 0.04)])) }
            switch error {
            case .shieldRefusedOverflow:
                host?.sceneMessage(String(localized: "The tray is full and nothing fits that item yet. Try another one, or undo."))
            case .compartmentBlocked:
                host?.sceneMessage(String(localized: "Move what's resting on it first."))
            case .slotDoesNotAccept:
                host?.sceneMessage(String(localized: "That basket wants something else."))
            default: break
            }
            return false
        }
    }

    /// Plays a batch of engine events in order, without ever blocking further input.
    func animate(_ events: [GameEvent]) {
        var t: TimeInterval = 0
        var flightEnd: TimeInterval = 0
        let level = session.level
        for e in events {
            switch e {
            case .wiped(let p):
                pieces[p]?.setGrime(false)
                sparkle(at: pieces[p]?.position ?? .zero)
                app.audio.play("wipe")
                app.haptics.wipe()
            case .scrubbed(let s):
                if let n = stainNodes.removeValue(forKey: s) {
                    n.run(.sequence([.group([.fadeOut(withDuration: 0.4), .scale(to: 0.6, duration: 0.4)]), .removeFromParent()]))
                    sparkle(at: n.position)
                }
                app.audio.play("scrub")
                app.haptics.wipe()
            case .opened(let c):
                let comp = level.compartments[c]
                if let f = furniture[c] {
                    f.texture = Tex.get("furniture_\(comp.style.rawValue)_open")
                    f.run(.sequence([.scale(to: 1.05, duration: 0.08), .scale(to: 1, duration: 0.14)]))
                    f.alpha = 1
                }
                for p in comp.contents { pieces[p]?.run(.fadeIn(withDuration: 0.25)) }
                app.audio.play(comp.style == .drawer ? "drawer_open" : (comp.style == .lidbox ? "box_open" : "cabinet_open"))
                app.haptics.open()
            case .placed(let p, let slot):
                guard let node = pieces.removeValue(forKey: p), slot < slotSpecs.count, let spec = slotSpecs[slot],
                      let container = containers[spec] else { continue }
                fly(node, kind: level.pieces[p].kind, to: container, slot: slot, delay: t)
                flightEnd = max(flightEnd, t + flight)
                t += 0.03
            case .toTray(let p, _):
                guard let node = pieces.removeValue(forKey: p) else { continue }
                flyToTray(node, piece: p, delay: t)
                flightEnd = max(flightEnd, t + flight)
                t += 0.03
            case .trayToContainer(let p, _, let slot):
                let start = max(t, flightEnd)
                guard slot < slotSpecs.count, let spec = slotSpecs[slot], let container = containers[spec], let tnode = trayNode(p) else { continue }
                let item = SKSpriteNode(texture: Tex.object(level.pieces[p].kind), size: container.itemSize)
                let from = tnode.position
                tnode.removeFromParent()
                item.position = from
                item.zPosition = 600
                fxLayer.addChild(item)
                let target = landingPoint(in: container, slot: slot)
                item.run(.sequence([.wait(forDuration: start), arc(from: from, to: target, duration: flight)]), withKey: "fly")
                run(.wait(forDuration: start + flight)) { [weak self] in
                    container.receive(item, animated: true)
                    self?.app.audio.place(kind: level.pieces[p].kind)
                    self?.app.audio.play("tray_out", volume: 0.5)
                }
                flightEnd = max(flightEnd, start + flight)
                t = start + 0.05
            case .containerCompleted(let slot, let spec):
                let start = max(t, flightEnd) + 0.05
                if slot < slotSpecs.count { slotSpecs[slot] = nil }
                guard let node = containers[spec] else { continue }
                containers[spec] = nil
                run(.wait(forDuration: start)) { [weak self] in
                    guard let self else { return }
                    self.app.audio.play("container_complete")
                    self.app.haptics.complete()
                    self.sparkle(at: node.position, count: self.reduceMotion ? 3 : 10)
                    let lift: SKAction = self.reduceMotion ? .fadeOut(withDuration: 0.25)
                        : .group([.sequence([.scale(to: 1.12, duration: 0.12), .scale(to: 0.6, duration: 0.25)]),
                                  .moveBy(x: 0, y: 40, duration: 0.37), .sequence([.wait(forDuration: 0.15), .fadeOut(withDuration: 0.22)])])
                    node.run(.sequence([lift, .removeFromParent()]))
                }
                t = start + 0.3
            case .containerArrived(let slot, let spec):
                if slot < slotSpecs.count { slotSpecs[slot] = spec }
                let start = t
                let node = makeContainer(spec: spec, slot: slot)
                let final = node.position
                node.position = CGPoint(x: size.width + layout.containerSize.width, y: final.y)
                node.alpha = 0
                shelfLayer.addChild(node)
                node.run(.sequence([.wait(forDuration: start), .group([.move(to: final, duration: reduceMotion ? 0.12 : 0.32), .fadeIn(withDuration: 0.2)])]))
                run(.wait(forDuration: start)) { [weak self] in self?.app.audio.play("container_arrive", volume: 0.6) }
                t = start + 0.2
            case .won:
                finished = true
                run(.wait(forDuration: max(t, flightEnd) + 0.35)) { [weak self] in self?.celebrate() }
            case .lost:
                finished = true
                run(.wait(forDuration: max(t, flightEnd) + 0.25)) { [weak self] in
                    guard let self else { return }
                    self.app.audio.play("lose", volume: 0.7)
                    self.app.haptics.lose()
                    self.host?.sceneDidFinish(self.session.outcome)
                }
            }
        }
        run(.wait(forDuration: max(t, flightEnd) + 0.05)) { [weak self] in
            self?.buildNextUpIfNeeded()
            self?.layoutTray(animated: true)
        }
        layoutTray(animated: true)
        refreshAvailability(animated: true)
        updateGlow(animated: true)
    }

    private var lastNextSpec = -1
    private func buildNextUpIfNeeded() {
        if lastNextSpec != session.state.nextSpec {
            lastNextSpec = session.state.nextSpec
            buildNextUp()
        }
    }

    private func arc(from a: CGPoint, to b: CGPoint, duration: TimeInterval) -> SKAction {
        if reduceMotion { return .move(to: b, duration: duration) }
        let path = CGMutablePath()
        path.move(to: a)
        let control = CGPoint(x: (a.x + b.x) / 2, y: max(a.y, b.y) + 60)
        path.addQuadCurve(to: b, control: control)
        let follow = SKAction.follow(path, asOffset: false, orientToPath: false, duration: duration)
        follow.timingMode = .easeInEaseOut
        return follow
    }

    /// Where an item will rest in a container, using the slot's final shelf position (a newly
    /// arrived container may still be sliding in from off-screen).
    private func landingPoint(in container: ContainerNode, slot: Int) -> CGPoint {
        let offset = container.reserveSpot()
        let base = slot < layout.slotCenters.count ? layout.slotCenters[slot] : container.position
        return CGPoint(x: base.x + offset.x, y: base.y + offset.y)
    }

    private func fly(_ node: PieceNode, kind: String, to container: ContainerNode, slot: Int, delay: TimeInterval) {
        let from = node.convert(.zero, to: self)
        node.move(toParent: fxLayer)
        node.position = from
        node.zPosition = 600
        let target = landingPoint(in: container, slot: slot)
        let scale = container.itemSize.width / max(1, node.baseSize.width)
        app.audio.pick(kind: kind)
        app.haptics.pick(kind: kind)
        node.run(.sequence([
            .wait(forDuration: delay),
            .group([arc(from: from, to: target, duration: flight), .scale(to: scale, duration: flight), .rotate(toAngle: 0, duration: flight)]),
        ]), withKey: "fly")
        run(.wait(forDuration: delay + flight)) { [weak self] in
            node.shadow.isHidden = true
            container.receive(node, animated: true)
            node.setScale(scale)
            self?.app.audio.place(kind: kind)
            self?.app.haptics.place()
        }
    }

    private func flyToTray(_ node: PieceNode, piece: Int, delay: TimeInterval) {
        let from = node.position
        node.removeFromParent()
        let item = SKSpriteNode(texture: Tex.object(node.kind), size: node.baseSize)
        item.name = "tray-\(piece)"
        item.position = from
        item.zPosition = 5
        trayLayer.addChild(item)
        let idx = session.state.tray.firstIndex(of: piece) ?? 0
        let cell = layout.trayCells[min(idx, layout.trayCells.count - 1)]
        let scale = layout.trayCellSize * 0.86 / max(1, node.baseSize.width)
        app.audio.pick(kind: node.kind)
        app.haptics.tray()
        item.run(.sequence([.wait(forDuration: delay), .group([arc(from: from, to: cell, duration: flight), .scale(to: scale, duration: flight)]),
                            .run { [weak self] in
                                item.setScale(1)
                                item.size = CGSize(width: self?.layout.trayCellSize ?? 50, height: self?.layout.trayCellSize ?? 50)
                                item.setScale(0.86)
                                self?.app.audio.play("tray_in", volume: 0.7)
                                self?.layoutTray(animated: true)
                            }]), withKey: "fly")
    }

    // MARK: - Effects

    func sparkle(at p: CGPoint, count: Int = 5) {
        let n = reduceMotion ? min(count, 2) : count
        for _ in 0..<n {
            let s = SKSpriteNode(imageNamed: "sparkle")
            let size = CGFloat.random(in: 10...22)
            s.size = CGSize(width: size, height: size)
            s.position = CGPoint(x: p.x + .random(in: -24...24), y: p.y + .random(in: -24...24))
            s.alpha = 0
            fxLayer.addChild(s)
            s.run(.sequence([.group([.fadeIn(withDuration: 0.1), .moveBy(x: 0, y: 26, duration: 0.5), .rotate(byAngle: .pi / 2, duration: 0.5)]),
                             .fadeOut(withDuration: 0.25), .removeFromParent()]))
        }
    }

    private func celebrate() {
        app.audio.play("win")
        app.haptics.win()
        dim.run(.fadeAlpha(to: 0, duration: 0.6))
        if !reduceMotion {
            for i in 0..<18 {
                let x = CGFloat(i % 6) / 5 * size.width * 0.8 + size.width * 0.1
                let y = layout.fieldRect.midY + CGFloat(i / 6 - 1) * layout.fieldRect.height * 0.3
                run(.wait(forDuration: Double(i) * 0.04)) { [weak self] in self?.sparkle(at: CGPoint(x: x, y: y), count: 3) }
            }
        }
        run(.wait(forDuration: reduceMotion ? 0.3 : 1.0)) { [weak self] in
            guard let self else { return }
            self.host?.sceneDidFinish(self.session.outcome)
        }
    }

    // MARK: - Hints & external actions

    func showHint(_ move: Move) {
        clearHint()
        let center: CGPoint
        let radius: CGFloat
        switch move {
        case .collect(let p, _), .wipe(let p):
            guard let node = pieces[p] else { return }
            center = node.position; radius = node.baseSize.width * 0.6
        case .open(let c):
            guard let node = furniture[c] else { return }
            center = node.position; radius = node.size.width * 0.5
        case .scrub(let s):
            guard let node = stainNodes[s] else { return }
            center = node.position; radius = node.size.width * 0.5
        case .booster: return
        }
        let ring = SKShapeNode(circleOfRadius: radius)
        ring.strokeColor = SKColor(red: 1, green: 0.82, blue: 0.3, alpha: 1)
        ring.lineWidth = 5
        ring.glowWidth = 8
        ring.position = center
        ring.zPosition = 700
        fxLayer.addChild(ring)
        hintRing = ring
        let pulse = SKAction.sequence([.scale(to: 1.15, duration: 0.4), .scale(to: 0.95, duration: 0.4)])
        ring.run(.sequence([.repeat(pulse, count: 5), .fadeOut(withDuration: 0.3), .removeFromParent()]))
        if case .collect(let p, _) = move, let slot = session.acceptingSlots(for: p).first, let spec = session.state.slots[slot]?.spec {
            containers[spec]?.setHighlighted(true)
            run(.wait(forDuration: 3)) { [weak self] in self?.containers[spec]?.setHighlighted(false) }
        }
        app.audio.play("hint", volume: 0.6)
    }

    private func clearHint() {
        hintRing?.removeFromParent()
        hintRing = nil
    }

    /// After undo/restart/restore: rebuild instantly with a soft crossfade.
    func resync() {
        finished = session.isFinished
        lastNextSpec = -1
        rebuild()
        lastNextSpec = session.state.nextSpec
        fieldLayer.alpha = 0.6
        fieldLayer.run(.fadeIn(withDuration: 0.15))
    }
}

