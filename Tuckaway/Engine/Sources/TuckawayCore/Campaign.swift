import Foundation

/// Shipped level collections. All levels in every pack are generated offline by
/// `tuckaway-tool campaign`, validated (solver + replay) and stored in `levels.json`.
public enum PackID: String, Codable, CaseIterable, Sendable {
    case classic, deepClean = "deep_clean", closet, expert, grandTour = "grand_tour"

    public var levelCount: Int {
        switch self {
        case .classic: return 1000
        case .deepClean: return 100
        case .closet: return 100
        case .expert: return 150
        case .grandTour: return 120
        }
    }

    /// Premium packs require an entitlement (see Entitlements.swift).
    public var isPremium: Bool { self == .grandTour }

    var seedSalt: UInt64 {
        switch self {
        case .classic: return 0x7C1A_551C
        case .deepClean: return 0xDEE9_C1EA
        case .closet: return 0xC105_E7
        case .expert: return 0xE4_9E27
        case .grandTour: return 0x6_7A7D
        }
    }
}

/// What the planner wants for one level.
public struct PlannedLevel: Sendable {
    public var id: String
    public var seed: UInt64
    public var spec: GenerationSpec
    public var introduces: Mechanic?
    public var targetScore: Int
    public var tolerance: Int
    public var minCarefulWinRate: Int
    public var minCasualWinRate: Int
    /// How far acceptance may drift *above* target when the tuner widens. Levels may
    /// always come out easier than planned, but only slightly harder (players should
    /// never hit a surprise wall). Expert packs allow more.
    public var maxUpwardWiden: Int = 4

    func accepts(_ m: DifficultyMetrics, widen: Int) -> Bool {
        let up = m.score - targetScore, down = targetScore - m.score
        return up <= tolerance + min(widen, maxUpwardWiden)
            && down <= tolerance + widen
            && m.carefulWinRate >= max(0, minCarefulWinRate - min(widen, 10))
            && m.casualWinRate >= max(0, minCasualWinRate - widen)
    }
}

public enum CampaignPlanner {
    /// Classic campaign level `n` (1-based).
    public static func classic(_ n: Int, catalog: Catalog = .shared) -> PlannedLevel {
        let envs = catalog.environments
        let chapter = (n - 1) / 10
        let env = envs[chapter % envs.count].id
        let seed = SeededRandom.derive(PackID.classic.seedSalt, UInt64(n))
        let t = classicTarget(n)
        var spec = GenerationSpec(environment: env, containerCount: 3)
        var intro: Mechanic? = nil
        var minCasual = 0

        switch n {
        case 1:
            spec.containerCount = 3; spec.activeSlots = 3; spec.pileCount = 2; spec.burial = 0; spec.density = 0
            intro = .tapToTuck; minCasual = 90
        case 2:
            spec.containerCount = 4; spec.activeSlots = 2; spec.pileCount = 2; spec.burial = 0; spec.density = 10
            intro = .tray; minCasual = 80
        case 3:
            spec.containerCount = 4; spec.activeSlots = 3; spec.pileCount = 2; spec.burial = 10; spec.density = 20
            minCasual = 80
        default:
            spec.containerCount = min(18, 4 + Int(Double(n).squareRoot() / 2.2) + t / 15)
            spec.activeSlots = (t < 30 || n % 4 == 0) ? 3 : 2
            spec.pileCount = 2 + n % 3 + (spec.containerCount > 10 ? 1 : 0)
            spec.burial = max(0, min(95, t * 3 / 2))
            spec.density = max(25, min(85, 25 + t))
            if n <= 10 { minCasual = 55 }
        }
        spec.trayCapacity = t < 22 ? 7 : (t < 40 ? 6 : 5)
        if n >= 12 { spec.compartments = n == 12 || n % 3 == 0 ? 1 : (n % 7 == 0 ? 2 : 0) }
        if n >= 20 { spec.categoryContainers = (n == 20 || n % 4 == 0 ? 1 : 0) + (n >= 150 && n % 9 == 0 ? 1 : 0) }
        if n >= 30 && (n == 30 || chapter % 3 == 2) { spec.grimePercent = 20 }
        if n >= 40 && (n == 40 || n % 5 == 0) { spec.materialContainers = 1 }
        if n >= 50 && (n == 50 || n % 2 == 0) { spec.capacityVariety = true }
        if n >= 60 && (n == 60 || n % 8 == 4) { spec.setContainers = 1 }
        switch n {
        case 4: intro = .layers
        case 7: intro = .nextUp
        case 12: intro = .drawers
        case 20: intro = .categoryBins
        case 30: intro = .grime
        case 40: intro = .materialBins
        case 50: intro = .capacities
        case 60: intro = .outfitSets
        case 80: intro = .peek
        default: break
        }
        return PlannedLevel(id: String(format: "c%04d", n), seed: seed, spec: spec, introduces: intro,
                            targetScore: t, tolerance: n <= 10 ? 12 : 9,
                            minCarefulWinRate: t < 40 ? 60 : 30, minCasualWinRate: minCasual)
    }

    /// Target difficulty score: gentle start, slow rise, and a 10-level sawtooth with a
    /// tougher finale per chapter and a breather right after it.
    public static func classicTarget(_ n: Int) -> Int {
        if n <= 3 { return 5 }
        if n <= 10 { return 8 + (n - 3) * 2 }
        let base = 18.0 + 34.0 * (1.0 - exp(-Double(n - 10) / 300.0))
        let saw = [-8, -4, 0, 3, -6, 1, 5, -3, 6, 9][(n - 1) % 10]
        return max(5, min(58, Int(base.rounded()) + saw))
    }

    public static func deepClean(_ n: Int, catalog: Catalog = .shared) -> PlannedLevel {
        let envs = catalog.environments
        let env = envs[(n * 7) % envs.count].id
        var spec = GenerationSpec(environment: env, containerCount: min(14, 5 + n / 12))
        spec.grimePercent = 35 + (n * 5) % 30
        spec.stains = 3 + n % 6
        spec.compartments = 1 + n % 3
        spec.pileCount = 3 + n % 2
        spec.trayCapacity = 7 - (n > 60 ? 1 : 0)
        spec.activeSlots = 3
        let t = min(45, 12 + n / 3)
        spec.burial = t; spec.density = 40 + n / 4
        return PlannedLevel(id: String(format: "d%03d", n), seed: SeededRandom.derive(PackID.deepClean.seedSalt, UInt64(n)),
                            spec: spec, introduces: n == 1 ? .grime : nil, targetScore: t, tolerance: 12,
                            minCarefulWinRate: 60, minCasualWinRate: 0)
    }

    public static let closetEnvironments = ["walkin_closet", "laundry_room", "luxury_apartment", "makeup_station", "hotel_suite"]

    public static func closet(_ n: Int) -> PlannedLevel {
        let env = closetEnvironments[(n - 1) % closetEnvironments.count]
        var spec = GenerationSpec(environment: env, containerCount: min(14, 5 + n / 10))
        spec.setContainers = env == "makeup_station" ? 0 : 1 + (n % 3)
        spec.categoryContainers = n % 2
        spec.capacityVariety = n > 30
        spec.compartments = n % 4 == 0 ? 2 : 1
        spec.pileCount = 3
        let t = min(55, 15 + n * 2 / 5)
        spec.trayCapacity = t < 35 ? 7 : 6
        spec.activeSlots = 3
        spec.burial = t * 3 / 2; spec.density = 35 + t / 2
        return PlannedLevel(id: String(format: "w%03d", n), seed: SeededRandom.derive(PackID.closet.seedSalt, UInt64(n)),
                            spec: spec, introduces: n == 1 ? .outfitSets : nil, targetScore: t, tolerance: 12,
                            minCarefulWinRate: 40, minCasualWinRate: 0)
    }

    public static func expert(_ n: Int, catalog: Catalog = .shared) -> PlannedLevel {
        let envs = catalog.environments
        let env = envs[(n * 11) % envs.count].id
        var spec = GenerationSpec(environment: env, containerCount: min(20, 10 + n / 15))
        spec.trayCapacity = n > 75 ? 4 : 5
        spec.activeSlots = 2
        spec.burial = 85; spec.density = 75
        spec.pileCount = 4
        spec.compartments = n % 3
        spec.categoryContainers = 1 + n % 2
        spec.materialContainers = n % 3 == 0 ? 1 : 0
        spec.setContainers = n % 4 == 0 ? 1 : 0
        spec.capacityVariety = true
        let t = min(80, 64 + n / 10)
        var plan = PlannedLevel(id: String(format: "x%03d", n), seed: SeededRandom.derive(PackID.expert.seedSalt, UInt64(n)),
                                spec: spec, introduces: nil, targetScore: t, tolerance: 12,
                                minCarefulWinRate: 5, minCasualWinRate: 0)
        plan.maxUpwardWiden = 20
        return plan
    }

    public static func grandTour(_ n: Int, catalog: Catalog = .shared) -> PlannedLevel {
        let envs = catalog.environments
        let env = envs[(n - 1) % envs.count].id
        var spec = GenerationSpec(environment: env, containerCount: min(16, 8 + n / 12))
        spec.trayCapacity = 6; spec.activeSlots = n % 3 == 0 ? 3 : 2
        spec.burial = 60; spec.density = 60; spec.pileCount = 3 + n % 3
        spec.compartments = 1 + n % 2; spec.categoryContainers = n % 2; spec.grimePercent = n % 4 == 0 ? 25 : 0
        spec.stains = n % 5 == 0 ? 3 : 0
        spec.capacityVariety = n % 2 == 1
        let t = min(64, 38 + n / 5)
        return PlannedLevel(id: String(format: "g%03d", n), seed: SeededRandom.derive(PackID.grandTour.seedSalt, UInt64(n)),
                            spec: spec, introduces: nil, targetScore: t, tolerance: 10,
                            minCarefulWinRate: 30, minCasualWinRate: 0)
    }

    public static func plan(_ pack: PackID, _ n: Int, catalog: Catalog = .shared) -> PlannedLevel {
        switch pack {
        case .classic: return classic(n, catalog: catalog)
        case .deepClean: return deepClean(n, catalog: catalog)
        case .closet: return closet(n)
        case .expert: return expert(n, catalog: catalog)
        case .grandTour: return grandTour(n, catalog: catalog)
        }
    }
}

/// Builds a planned level, steering the generator until measured difficulty is on target.
public struct TunedBuilder: Sendable {
    public var generator: LevelGenerator

    public init(generator: LevelGenerator = LevelGenerator()) { self.generator = generator }

    public struct Outcome: Sendable {
        public let level: Level
        public let rounds: Int
        public let attempts: Int
        /// How far acceptance had to widen (0 = on target).
        public let widened: Int
    }

    public func build(_ plan: PlannedLevel) throws -> Outcome {
        var spec = plan.spec
        var gen = generator
        gen.maxAttempts = 10
        var totalAttempts = 0
        let widenSteps = [0, 0, 4, 8, 14, 22, 30, 40]
        for (round, widen) in widenSteps.enumerated() {
            var scores: [Int] = []
            do {
                let g = try gen.generate(spec, seed: SeededRandom.derive(plan.seed, UInt64(round)), id: plan.id,
                                         requires: plan.introduces) { m in
                    scores.append(m.score)
                    return plan.accepts(m, widen: widen)
                }
                totalAttempts += g.attempts
                var level = g.level
                level.introduces = plan.introduces
                return Outcome(level: level, rounds: round + 1, attempts: totalAttempts, widened: widen)
            } catch {
                totalAttempts += gen.maxAttempts
                // Steer: compare the median measured score with the target.
                // No valid candidate at all means the knobs are too harsh. Overlapping flexible
                // containers are the usual culprit, so shed one (never the mechanic being taught).
                if scores.isEmpty {
                    if spec.setContainers > 0 && plan.introduces != .outfitSets { spec.setContainers -= 1 }
                    else if spec.materialContainers > 0 && plan.introduces != .materialBins { spec.materialContainers -= 1 }
                    else if spec.categoryContainers > 1 { spec.categoryContainers -= 1 }
                }
                let median = scores.isEmpty ? Int.max : scores.sorted()[scores.count / 2]
                if median > plan.targetScore {
                    if spec.burial > 10 { spec.burial = max(0, spec.burial - 20) }
                    else if spec.trayCapacity < 8 { spec.trayCapacity += 1 }
                    else { spec.activeSlots = min(4, spec.activeSlots + 1) }
                    if spec.trayCapacity < 7 && (scores.isEmpty || median > plan.targetScore + 20) { spec.trayCapacity += 1 }
                } else {
                    if spec.burial < 90 { spec.burial = min(100, spec.burial + 20) }
                    else if spec.trayCapacity > 4 { spec.trayCapacity -= 1 }
                    else { spec.activeSlots = max(1, spec.activeSlots - 1) }
                }
            }
        }
        // Safety net: a deliberately gentler variant. A level may miss its target only by
        // being easier, never harder.
        var safe = plan.spec
        safe.burial = 0
        safe.trayCapacity = max(safe.trayCapacity, 7)
        safe.activeSlots = max(3, safe.activeSlots)
        safe.setContainers = plan.introduces == .outfitSets ? 1 : 0
        safe.materialContainers = plan.introduces == .materialBins ? 1 : 0
        safe.categoryContainers = min(1, safe.categoryContainers)
        gen.maxAttempts = 40
        if let g = try? gen.generate(safe, seed: SeededRandom.derive(plan.seed, 999), id: plan.id, requires: plan.introduces, accept: { m in
            m.score <= plan.targetScore + plan.tolerance && m.carefulWinRate >= 50
        }) {
            var level = g.level
            level.introduces = plan.introduces
            return Outcome(level: level, rounds: widenSteps.count + 1, attempts: totalAttempts + g.attempts, widened: 99)
        }
        throw GeneratorError.noValidLevel("could not reach target for \(plan.id)")
    }
}

/// The shipped level file.
public struct LevelLibrary: Codable, Sendable {
    public var formatVersion: Int
    public var generatorVersion: Int
    public var packs: [String: [Level]]

    public static let currentGeneratorVersion = 1

    public init(formatVersion: Int = 1, generatorVersion: Int = LevelLibrary.currentGeneratorVersion, packs: [String: [Level]]) {
        self.formatVersion = formatVersion; self.generatorVersion = generatorVersion; self.packs = packs
    }

    public func levels(_ pack: PackID) -> [Level] { packs[pack.rawValue] ?? [] }

    public static func load(from data: Data) throws -> LevelLibrary {
        try JSONDecoder().decode(LevelLibrary.self, from: data)
    }

    /// The library bundled with the engine (nil if it has not been generated yet).
    public static let bundled: LevelLibrary? = {
        guard let url = Bundle.module.url(forResource: "levels", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? load(from: data)
    }()

    public func encoded() throws -> Data {
        let e = JSONEncoder()
        e.outputFormatting = [.sortedKeys]
        return try e.encode(self)
    }
}
