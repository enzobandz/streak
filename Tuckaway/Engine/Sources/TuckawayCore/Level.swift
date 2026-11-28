import Foundation

/// Which pieces a container accepts.
///
/// Auto-placement priority (when a tapped item fits several containers):
/// exact kind, then outfit set, then category, then material; ties go to the leftmost slot.
public enum ContainerRule: Hashable, Sendable, Codable {
    /// Exactly one object type, shown as a picture of that object ("3 mugs").
    case kind(String)
    /// Any object of a category ("Any fruit").
    case category(String)
    /// Any object whose single, obvious material matches ("Anything glass").
    case material(String)
    /// One object from each listed category ("Outfit: top + bottoms + shoes").
    case set([String])

    public var priority: Int {
        switch self {
        case .kind: return 0
        case .set: return 1
        case .category: return 2
        case .material: return 3
        }
    }

    public var isFlexible: Bool { if case .kind = self { return false } else { return true } }

    public var code: String {
        switch self {
        case .kind(let k): return "k:" + k
        case .category(let c): return "c:" + c
        case .material(let m): return "m:" + m
        case .set(let cats): return "s:" + cats.joined(separator: ",")
        }
    }

    public init?(code: String) {
        guard code.count > 2 else { return nil }
        let value = String(code.dropFirst(2))
        switch code.prefix(2) {
        case "k:": self = .kind(value)
        case "c:": self = .category(value)
        case "m:": self = .material(value)
        case "s:": self = .set(value.split(separator: ",").map(String.init))
        default: return nil
        }
    }

    public init(from decoder: Decoder) throws {
        let s = try decoder.singleValueContainer().decode(String.self)
        guard let r = ContainerRule(code: s) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "bad rule \(s)"))
        }
        self = r
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(code)
    }
}

/// Visual style of a container, chosen to suit what it holds.
public enum ContainerStyle: String, Codable, Sendable, CaseIterable {
    case basket, box, crate, jar, tray, rack, bin, hamper, caddy, giftbox
}

public struct ContainerSpec: Hashable, Sendable, Codable {
    public var rule: ContainerRule
    public var capacity: Int
    public var style: ContainerStyle

    public init(rule: ContainerRule, capacity: Int, style: ContainerStyle) {
        self.rule = rule; self.capacity = capacity; self.style = style
    }
}

public enum CompartmentStyle: String, Codable, Sendable, CaseIterable {
    case drawer, cabinet, chest, lidbox
}

/// A closed drawer/cabinet/box. Its contents can't be taken until it is opened, and it
/// can't be opened while any of its `blockers` still rests on it. Opening costs nothing.
public struct Compartment: Hashable, Sendable, Codable {
    public var style: CompartmentStyle
    public var x: Int, y: Int, w: Int, h: Int
    public var blockers: [Int]
    public var contents: [Int]

    public init(style: CompartmentStyle, x: Int, y: Int, w: Int, h: Int, blockers: [Int] = [], contents: [Int] = []) {
        self.style = style; self.x = x; self.y = y; self.w = w; self.h = h
        self.blockers = blockers; self.contents = contents
    }
}

/// A floor/surface stain (Deep Clean). It can be scrubbed once nothing rests on it, and the
/// level is only complete when every stain is clean. Scrubbing is free and never fails, so
/// stains can't make a level unsolvable.
public struct Stain: Hashable, Sendable, Codable {
    public var x: Int, y: Int, r: Int
    public var blockers: [Int]
    public init(x: Int, y: Int, r: Int, blockers: [Int] = []) { self.x = x; self.y = y; self.r = r; self.blockers = blockers }
}

/// One object instance on the play field.
public struct Piece: Hashable, Sendable, Codable {
    public var kind: String
    /// Centre in level units (field is 1000 x 1000).
    public var x: Int, y: Int
    public var rotation: Int
    /// Draw order; higher is on top. Unique per level.
    public var layer: Int
    /// Index of the compartment holding this piece, or -1.
    public var compartment: Int
    /// Wipes needed before the piece can be collected (Deep Clean).
    public var grime: Int
    /// Pieces resting on top of this one; all must be gone before it can be taken.
    public var blockers: [Int]

    public init(kind: String, x: Int, y: Int, rotation: Int = 0, layer: Int, compartment: Int = -1, grime: Int = 0, blockers: [Int] = []) {
        self.kind = kind; self.x = x; self.y = y; self.rotation = rotation; self.layer = layer
        self.compartment = compartment; self.grime = grime; self.blockers = blockers
    }

    // Compact array encoding keeps shipped level data small.
    public init(from decoder: Decoder) throws {
        var c = try decoder.unkeyedContainer()
        kind = try c.decode(String.self)
        x = try c.decode(Int.self); y = try c.decode(Int.self)
        rotation = try c.decode(Int.self); layer = try c.decode(Int.self)
        compartment = try c.decode(Int.self); grime = try c.decode(Int.self)
        blockers = try c.decode([Int].self)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.unkeyedContainer()
        try c.encode(kind); try c.encode(x); try c.encode(y)
        try c.encode(rotation); try c.encode(layer); try c.encode(compartment); try c.encode(grime)
        try c.encode(blockers)
    }
}

public enum DifficultyTier: Int, Codable, Sendable, CaseIterable, Comparable {
    case relaxed = 0, easy, medium, hard, expert
    public static func < (a: Self, b: Self) -> Bool { a.rawValue < b.rawValue }
    public var key: String { ["relaxed", "easy", "medium", "hard", "expert"][rawValue] }
}

/// Measured (not guessed) difficulty of a level. See Difficulty.swift.
public struct DifficultyMetrics: Hashable, Sendable, Codable {
    public var pieces: Int
    public var containers: Int
    public var distinctKinds: Int
    public var maxDepth: Int
    public var blockedAtStart: Int
    public var hiddenInCompartments: Int
    public var flexibleContainers: Int
    public var trayCapacity: Int
    public var activeSlots: Int
    public var solverNodes: Int
    public var peakTray: Int
    /// Percentage of simulated casual playthroughs that win.
    public var casualWinRate: Int
    /// Percentage of simulated careful playthroughs that win.
    public var carefulWinRate: Int
    public var score: Int
    public var tier: DifficultyTier
}

/// Tutorial / mechanic introduction shown before or during a level.
public enum Mechanic: String, Codable, Sendable, CaseIterable {
    case tapToTuck, tray, layers, nextUp, drawers, categoryBins, grime, materialBins, capacities, outfitSets, peek
}

public struct Level: Hashable, Sendable, Codable, Identifiable {
    public var id: String
    public var seed: UInt64
    public var environment: String
    public var pieces: [Piece]
    public var compartments: [Compartment]
    public var stains: [Stain] = []
    /// Container queue in arrival order.
    public var containers: [ContainerSpec]
    /// How many containers are open at once.
    public var activeSlots: Int
    /// Holding-tray slots. `Level.unlimitedTray` means no tray limit (Zen).
    public var trayCapacity: Int
    public var introduces: Mechanic?
    public var metrics: DifficultyMetrics?
    /// A verified winning move sequence (from the initial state).
    public var solution: [Move]?

    public static let unlimitedTray = 999

    private enum CodingKeys: String, CodingKey {
        case id, seed, environment, pieces, compartments, stains, containers, activeSlots, trayCapacity, introduces, metrics, solution
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        seed = try c.decode(UInt64.self, forKey: .seed)
        environment = try c.decode(String.self, forKey: .environment)
        pieces = try c.decode([Piece].self, forKey: .pieces)
        compartments = try c.decodeIfPresent([Compartment].self, forKey: .compartments) ?? []
        stains = try c.decodeIfPresent([Stain].self, forKey: .stains) ?? []
        containers = try c.decode([ContainerSpec].self, forKey: .containers)
        activeSlots = try c.decode(Int.self, forKey: .activeSlots)
        trayCapacity = try c.decode(Int.self, forKey: .trayCapacity)
        introduces = try c.decodeIfPresent(Mechanic.self, forKey: .introduces)
        metrics = try c.decodeIfPresent(DifficultyMetrics.self, forKey: .metrics)
        solution = try c.decodeIfPresent([Move].self, forKey: .solution)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id); try c.encode(seed, forKey: .seed); try c.encode(environment, forKey: .environment)
        try c.encode(pieces, forKey: .pieces)
        if !compartments.isEmpty { try c.encode(compartments, forKey: .compartments) }
        if !stains.isEmpty { try c.encode(stains, forKey: .stains) }
        try c.encode(containers, forKey: .containers)
        try c.encode(activeSlots, forKey: .activeSlots); try c.encode(trayCapacity, forKey: .trayCapacity)
        try c.encodeIfPresent(introduces, forKey: .introduces)
        try c.encodeIfPresent(metrics, forKey: .metrics)
        try c.encodeIfPresent(solution, forKey: .solution)
    }

    public init(id: String, seed: UInt64, environment: String, pieces: [Piece], compartments: [Compartment],
                containers: [ContainerSpec], activeSlots: Int, trayCapacity: Int, introduces: Mechanic? = nil,
                metrics: DifficultyMetrics? = nil, solution: [Move]? = nil) {
        self.id = id; self.seed = seed; self.environment = environment; self.pieces = pieces
        self.compartments = compartments; self.containers = containers; self.activeSlots = activeSlots
        self.trayCapacity = trayCapacity; self.introduces = introduces; self.metrics = metrics; self.solution = solution
    }

    public var totalCapacity: Int { containers.reduce(0) { $0 + $1.capacity } }

    /// Whether this level actually exercises a mechanic (tutorial levels must).
    public func uses(_ m: Mechanic) -> Bool {
        switch m {
        case .tapToTuck: return !pieces.isEmpty
        case .tray: return containers.count > activeSlots
        case .layers, .peek: return pieces.contains { !$0.blockers.isEmpty }
        case .nextUp: return containers.count > activeSlots
        case .drawers: return !compartments.isEmpty
        case .categoryBins: return containers.contains { if case .category = $0.rule { return true }; return false }
        case .grime: return pieces.contains { $0.grime > 0 }
        case .materialBins: return containers.contains { if case .material = $0.rule { return true }; return false }
        case .capacities: return containers.contains { $0.capacity != 3 }
        case .outfitSets: return containers.contains { if case .set = $0.rule { return true }; return false }
        }
    }

    /// Order-independent structural fingerprint used for duplicate detection.
    public var fingerprint: UInt64 {
        var parts: [String] = [environment, "t\(trayCapacity)", "a\(activeSlots)"]
        parts += containers.map { $0.rule.code + "/\($0.capacity)" }
        parts += pieces.map { "\($0.kind)@\($0.x / 25),\($0.y / 25)" }.sorted()
        return StableHash.fnv1a(parts.joined(separator: "|"))
    }
}

/// Where a collected piece should go.
public enum Target: Hashable, Sendable {
    /// Best accepting container, otherwise the tray.
    case auto
    /// A specific active container slot (drag & drop).
    case slot(Int)
    /// The holding tray (only legal when no container accepts the piece).
    case tray
}

public enum Move: Hashable, Sendable, Codable {
    case collect(piece: Int, target: Target)
    case open(compartment: Int)
    case wipe(piece: Int)
    case scrub(stain: Int)
    /// Optional booster use (never generated by the solver).
    case booster(BoosterKind)

    public var code: String {
        switch self {
        case .collect(let p, .auto): return "c\(p)"
        case .collect(let p, .tray): return "c\(p)t"
        case .collect(let p, .slot(let s)): return "c\(p)@\(s)"
        case .open(let c): return "o\(c)"
        case .wipe(let p): return "w\(p)"
        case .scrub(let s): return "s\(s)"
        case .booster(.extraSlot): return "bx"
        case .booster(.magnet): return "bm"
        }
    }

    public init?(code: String) {
        guard let head = code.first else { return nil }
        let body = code.dropFirst()
        switch head {
        case "o": guard let c = Int(body) else { return nil }; self = .open(compartment: c)
        case "w": guard let p = Int(body) else { return nil }; self = .wipe(piece: p)
        case "s": guard let s = Int(body) else { return nil }; self = .scrub(stain: s)
        case "b":
            switch body { case "x": self = .booster(.extraSlot); case "m": self = .booster(.magnet); default: return nil }
        case "c":
            if body.hasSuffix("t"), let p = Int(body.dropLast()) { self = .collect(piece: p, target: .tray) }
            else if let at = body.firstIndex(of: "@"), let p = Int(body[..<at]), let s = Int(body[body.index(after: at)...]) {
                self = .collect(piece: p, target: .slot(s))
            } else if let p = Int(body) { self = .collect(piece: p, target: .auto) }
            else { return nil }
        default: return nil
        }
    }

    public init(from decoder: Decoder) throws {
        let s = try decoder.singleValueContainer().decode(String.self)
        guard let m = Move(code: s) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "bad move \(s)"))
        }
        self = m
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(code)
    }
}
