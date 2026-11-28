import Foundation

/// Knobs for one generated level. Difficulty is *measured* afterwards; these only steer it.
public struct GenerationSpec: Hashable, Sendable, Codable {
    public var environment: String
    public var containerCount: Int
    /// Allow 2- and 4-item containers besides the standard 3.
    public var capacityVariety: Bool = false
    public var activeSlots: Int = 3
    public var trayCapacity: Int = 7
    public var pileCount: Int = 3
    /// 0 = items for early containers lie on top (gentle) ... 100 = they are buried (demanding).
    public var burial: Int = 20
    /// 0...100 how tightly piles are packed (more overlap = more layers).
    public var density: Int = 40
    public var compartments: Int = 0
    public var grimePercent: Int = 0
    /// Deep Clean floor stains hidden under the clutter.
    public var stains: Int = 0
    public var categoryContainers: Int = 0
    public var materialContainers: Int = 0
    public var setContainers: Int = 0
    /// Distinct object types to use (nil = derived from container count).
    public var distinctKinds: Int? = nil

    public init(environment: String, containerCount: Int) {
        self.environment = environment
        self.containerCount = containerCount
    }
}

public enum GeneratorError: Error, CustomStringConvertible {
    case unknownEnvironment(String)
    case noValidLevel(String)
    public var description: String {
        switch self {
        case .unknownEnvironment(let e): return "unknown environment \(e)"
        case .noValidLevel(let why): return "no valid level: \(why)"
        }
    }
}

public struct GeneratedLevel: Sendable {
    public let level: Level
    public let attempts: Int
    public let report: ValidationReport
}

public struct LevelGenerator: Sendable {
    public let catalog: Catalog
    public var solverBudget: Int = 60_000
    public var maxAttempts: Int = 24

    public init(catalog: Catalog = .shared) { self.catalog = catalog }

    /// Generates, validates and measures a level. Deterministic in (spec, seed).
    public func generate(_ spec: GenerationSpec, seed: UInt64, id: String, requires mechanic: Mechanic? = nil,
                         accept: (DifficultyMetrics) -> Bool = { _ in true }) throws -> GeneratedLevel {
        guard catalog.environment(spec.environment) != nil else { throw GeneratorError.unknownEnvironment(spec.environment) }
        var lastReason = "not attempted"
        for attempt in 0..<maxAttempts {
            let s = SeededRandom.derive(seed, UInt64(attempt))
            guard let candidate = build(spec, seed: s, id: id) else { lastReason = "layout failed"; continue }
            if let mechanic, !candidate.uses(mechanic) { lastReason = "does not use \(mechanic)"; continue }
            let report = LevelValidator(catalog: catalog, solverBudget: solverBudget).validate(candidate)
            guard report.isValid, let metrics = report.metrics else {
                lastReason = report.errors.first ?? "invalid"
                continue
            }
            guard accept(metrics) else { lastReason = "difficulty \(metrics.score) outside target"; continue }
            var level = candidate
            level.metrics = metrics
            level.solution = report.solution
            return GeneratedLevel(level: level, attempts: attempt + 1, report: report)
        }
        throw GeneratorError.noValidLevel(lastReason)
    }

    // MARK: - Construction

    private struct Planned {
        var kind: String
        var queueIndex: Int
    }

    /// Builds a candidate layout without validating it (validation is a separate step).
    public func build(_ spec: GenerationSpec, seed: UInt64, id: String) -> Level? {
        guard let env = catalog.environment(spec.environment) else { return nil }
        var rng = SeededRandom(seed: seed)
        let envKinds = catalog.kinds(in: env)

        // 1. Container queue.
        var containers: [ContainerSpec] = []
        var pieceKinds: [[String]] = [] // per container, the kinds of its items

        func capacity() -> Int {
            guard spec.capacityVariety else { return 3 }
            let r = rng.int(10)
            return r < 2 ? 2 : (r < 8 ? 3 : 4)
        }

        var byCategory: [String: [KindInfo]] = [:]
        var categoryOrder: [String] = []
        for k in envKinds {
            if byCategory[k.category] == nil { categoryOrder.append(k.category) }
            byCategory[k.category, default: []].append(k)
        }
        let flexCategories = categoryOrder.filter { (byCategory[$0]?.count ?? 0) >= 2 }
        var byMaterial: [String: [KindInfo]] = [:]
        var materialOrder: [String] = []
        for k in envKinds where k.materialBinnable && (catalog.material(k.material)?.binnable ?? false) {
            if byMaterial[k.material] == nil { materialOrder.append(k.material) }
            byMaterial[k.material, default: []].append(k)
        }
        let flexMaterials = materialOrder.filter { (byMaterial[$0]?.count ?? 0) >= 2 }

        var remaining = spec.containerCount
        for _ in 0..<spec.setContainers where remaining > 0 && categoryOrder.count >= 3 {
            let cats = Array(rng.shuffled(categoryOrder).prefix(3))
            containers.append(ContainerSpec(rule: .set(cats), capacity: cats.count, style: .hamper))
            pieceKinds.append(cats.map { rng.pick(byCategory[$0]!).id })
            remaining -= 1
        }
        for _ in 0..<spec.categoryContainers where remaining > 0 && !flexCategories.isEmpty {
            let cat = rng.pick(flexCategories)
            let cap = capacity()
            containers.append(ContainerSpec(rule: .category(cat), capacity: cap, style: style(forCategory: cat, flexible: true, &rng)))
            pieceKinds.append((0..<cap).map { _ in rng.pick(byCategory[cat]!).id })
            remaining -= 1
        }
        for _ in 0..<spec.materialContainers where remaining > 0 && !flexMaterials.isEmpty {
            let mat = rng.pick(flexMaterials)
            let cap = capacity()
            containers.append(ContainerSpec(rule: .material(mat), capacity: cap, style: .bin))
            pieceKinds.append((0..<cap).map { _ in rng.pick(byMaterial[mat]!).id })
            remaining -= 1
        }
        let distinct = max(1, min(envKinds.count, spec.distinctKinds ?? max(2, min(envKinds.count, (remaining * 3 + 3) / 4))))
        let chosen = Array(rng.shuffled(envKinds).prefix(distinct))
        for i in 0..<max(0, remaining) {
            let k = chosen[i % chosen.count]
            let cap = capacity()
            containers.append(ContainerSpec(rule: .kind(k.id), capacity: cap, style: style(forCategory: k.category, flexible: false, &rng)))
            pieceKinds.append(Array(repeating: k.id, count: cap))
        }
        guard !containers.isEmpty else { return nil }

        // Shuffle arrival order (keeping container/items paired).
        var order = Array(containers.indices)
        rng.shuffle(&order)
        containers = order.map { containers[$0] }
        pieceKinds = order.map { pieceKinds[$0] }

        var planned: [Planned] = []
        for (q, kinds) in pieceKinds.enumerated() {
            for k in kinds { planned.append(Planned(kind: k, queueIndex: q)) }
        }
        guard planned.count <= PieceSet.capacity else { return nil }

        // 2. Placement order: first placed = bottom of the pile.
        let noise = max(40, containers.count * 25)
        let weight = 100 - 2 * max(0, min(100, spec.burial))
        var keyed: [(Int, Int)] = planned.indices.map { i in
            (planned[i].queueIndex * weight + rng.bell(noise), i)
        }
        keyed.sort { $0.0 != $1.0 ? $0.0 > $1.0 : $0.1 < $1.1 }
        let placementOrder = keyed.map { $0.1 }

        // 3. Compartments along the bottom of the field.
        var compartments: [Compartment] = []
        let compCount = max(0, min(3, spec.compartments))
        let pileBottom = compCount > 0 ? 790 : 955
        var inCompartment = [Int](repeating: -1, count: planned.count)
        if compCount > 0 {
            let w = min(300, (1000 - 40) / compCount - 24)
            let h = 190
            let styles: [CompartmentStyle] = [.drawer, .cabinet, .chest, .lidbox]
            let gap = (1000 - compCount * w) / (compCount + 1)
            for c in 0..<compCount {
                let cx = gap + w / 2 + c * (w + gap)
                compartments.append(Compartment(style: styles[rng.int(styles.count)], x: cx, y: 885, w: w, h: h))
            }
            // Hide items drawn from the lower part of the pile order (they'd be deep anyway).
            let perComp = max(2, min(4, planned.count / (compCount * 6) + 2))
            var candidates = Array(placementOrder.prefix(max(perComp * compCount, planned.count / 2)))
            rng.shuffle(&candidates)
            var cursor = 0
            for c in 0..<compCount {
                for _ in 0..<perComp where cursor < candidates.count {
                    inCompartment[candidates[cursor]] = c
                    compartments[c].contents.append(candidates[cursor])
                    cursor += 1
                }
            }
        }

        // 4. Pile centres.
        // More piles for bigger rooms so clutter covers the floor instead of forming towers.
        let piles = max(1, min(8, spec.pileCount + planned.count / 14))
        var centers: [(Int, Int)] = []
        let cols = piles <= 2 ? piles : (piles <= 4 ? 2 : 3)
        let rows = (piles + cols - 1) / cols
        let top = 110, bottom = pileBottom - 110
        for i in 0..<piles {
            let col = i % cols, row = i / cols
            let cx = 110 + (780 * (2 * col + 1)) / (2 * cols) + rng.bell(50)
            let cy = top + ((bottom - top) * (2 * row + 1)) / (2 * rows) + rng.bell(40)
            centers.append((max(120, min(880, cx)), max(top, min(bottom, cy))))
        }
        if compCount > 0 && piles >= 2 {
            // One pile leans on the furniture so some drawers start blocked.
            centers[piles - 1].1 = min(pileBottom - 30, centers[piles - 1].1 + 140)
        }

        // 5. Place pieces.
        var pieces = [Piece?](repeating: nil, count: planned.count)
        var layer = 0
        // Compartment contents sit inside their furniture, below everything.
        for (c, comp) in compartments.enumerated() {
            let n = comp.contents.count
            for (j, pi) in comp.contents.enumerated() {
                let x = comp.x - comp.w / 2 + (comp.w * (2 * j + 1)) / (2 * n)
                pieces[pi] = Piece(kind: planned[pi].kind, x: x, y: comp.y + 10, rotation: rng.int(in: -8...8),
                                   layer: layer, compartment: c)
                layer += 1
            }
        }
        let spread = 150 + (100 - max(0, min(100, spec.density))) * 26 / 10
        var placed: [(x: Int, y: Int, r: Int, idx: Int)] = []
        var pileCursor = rng.int(piles)
        for pi in placementOrder where inCompartment[pi] < 0 {
            guard let info = catalog.kind(planned[pi].kind) else { return nil }
            let r = info.radius
            var best: (Int, Int)? = nil
            for _ in 0..<12 {
                let c = centers[pileCursor]
                let x = max(r + 8, min(1000 - r - 8, c.0 + rng.bell(spread)))
                let y = max(r + 8, min(pileBottom + (compCount > 0 ? 60 : 0) - r, c.1 + rng.bell(spread * 3 / 4)))
                var ambiguous = false
                for q in placed {
                    let dx = x - q.x, dy = y - q.y
                    let d2 = dx * dx + dy * dy
                    let sum = r + q.r
                    let lo = (sum * 58 / 100) * (sum * 58 / 100), hi = (sum * 88 / 100) * (sum * 88 / 100)
                    if d2 >= lo && d2 < hi { ambiguous = true; break }
                    if d2 < (sum * 12 / 100) * (sum * 12 / 100) { ambiguous = true; break } // stacked exactly
                }
                best = (x, y)
                if !ambiguous { break }
            }
            let (x, y) = best!
            pieces[pi] = Piece(kind: planned[pi].kind, x: x, y: y, rotation: rng.int(in: -16...16), layer: layer)
            placed.append((x, y, r, pi))
            layer += 1
            if rng.chance(60) { pileCursor = (pileCursor + 1 + rng.int(max(1, piles - 1))) % piles }
        }
        var final = pieces.map { $0! }

        // 6. Blocking relations, derived purely from geometry and layer order.
        for i in final.indices where final[i].compartment < 0 {
            let ri = catalog.kind(final[i].kind)!.radius
            for j in final.indices where j != i && final[j].compartment < 0 && final[j].layer > final[i].layer {
                let rj = catalog.kind(final[j].kind)!.radius
                let dx = final[i].x - final[j].x, dy = final[i].y - final[j].y
                let lim = (ri + rj) * 58 / 100
                if dx * dx + dy * dy < lim * lim { final[i].blockers.append(j) }
            }
        }
        for c in compartments.indices {
            let comp = compartments[c]
            for j in final.indices where final[j].compartment < 0 {
                let r = catalog.kind(final[j].kind)!.radius
                let left = comp.x - comp.w / 2, right = comp.x + comp.w / 2, topY = comp.y - comp.h / 2
                if final[j].x > left - r / 3 && final[j].x < right + r / 3 && final[j].y + r * 2 / 5 > topY {
                    compartments[c].blockers.append(j)
                }
            }
        }

        // 7. Grime (Deep Clean).
        if spec.grimePercent > 0 {
            for i in final.indices where rng.chance(spec.grimePercent) { final[i].grime = 1 }
        }

        // 8. Stains under the piles (Deep Clean).
        var stains: [Stain] = []
        for _ in 0..<max(0, min(12, spec.stains)) {
            let c = centers[rng.int(centers.count)]
            let x = max(60, min(940, c.0 + rng.bell(spread)))
            let y = max(60, min(pileBottom - 40, c.1 + rng.bell(spread)))
            let r = rng.int(in: 38...62)
            var st = Stain(x: x, y: y, r: r)
            for j in final.indices where final[j].compartment < 0 {
                let pr = catalog.kind(final[j].kind)!.radius
                let dx = final[j].x - x, dy = final[j].y - y
                let lim = pr * 7 / 10 + r / 2
                if dx * dx + dy * dy < lim * lim { st.blockers.append(j) }
            }
            stains.append(st)
        }

        var level = Level(id: id, seed: seed, environment: env.id, pieces: final, compartments: compartments,
                          containers: containers, activeSlots: max(1, min(4, spec.activeSlots)),
                          trayCapacity: spec.trayCapacity)
        level.stains = stains
        return level
    }

    private func style(forCategory cat: String, flexible: Bool, _ rng: inout SeededRandom) -> ContainerStyle {
        switch cat {
        case "fruit", "vegetable": return rng.chance(50) ? .crate : .basket
        case "baked": return .tray
        case "groceries": return .crate
        case "drinkware", "tableware": return .rack
        case "utensil": return .caddy
        case "tops", "bottoms": return .hamper
        case "footwear": return .box
        case "accessory", "jewelry": return .box
        case "cosmetic", "toiletry", "stationery", "art", "sewing": return .caddy
        case "tool", "tech", "gaming", "music": return .bin
        case "holiday": return .giftbox
        default: return flexible ? .basket : (rng.chance(50) ? .basket : .box)
        }
    }
}
