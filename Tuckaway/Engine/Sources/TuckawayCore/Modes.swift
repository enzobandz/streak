import Foundation

public enum GameMode: String, Codable, CaseIterable, Sendable, Identifiable {
    case classic, zen, deepClean = "deep_clean", closet, perfectPlacement = "perfect_placement"
    case daily, endless, makeover, expert, speed

    public var id: String { rawValue }

    /// Player level required before a mode unlocks (keeps the first session focused).
    public var unlockAtClassicLevel: Int {
        switch self {
        case .classic: return 0
        case .zen: return 3
        case .daily: return 5
        case .makeover: return 6
        case .deepClean: return 8
        case .perfectPlacement: return 10
        case .endless: return 12
        case .closet: return 15
        case .speed: return 20
        case .expert: return 40
        }
    }

    public var rules: ModeRules {
        switch self {
        case .classic, .closet, .deepClean, .endless, .daily:
            return ModeRules(canLose: true, unlimitedTray: false, timed: false, boostersAllowed: self != .daily,
                             hintsAllowed: true, undoLimit: nil, interstitialEligible: self != .daily)
        case .zen:
            return ModeRules(canLose: false, unlimitedTray: true, timed: false, boostersAllowed: false,
                             hintsAllowed: true, undoLimit: nil, interstitialEligible: false)
        case .expert:
            return ModeRules(canLose: true, unlimitedTray: false, timed: false, boostersAllowed: false,
                             hintsAllowed: true, undoLimit: 3, interstitialEligible: true)
        case .speed:
            return ModeRules(canLose: true, unlimitedTray: false, timed: true, boostersAllowed: false,
                             hintsAllowed: false, undoLimit: 0, interstitialEligible: true)
        case .perfectPlacement, .makeover:
            return ModeRules(canLose: false, unlimitedTray: true, timed: false, boostersAllowed: false,
                             hintsAllowed: true, undoLimit: nil, interstitialEligible: false)
        }
    }
}

public struct ModeRules: Hashable, Sendable {
    public var canLose: Bool
    public var unlimitedTray: Bool
    public var timed: Bool
    public var boostersAllowed: Bool
    public var hintsAllowed: Bool
    /// nil = unlimited undo.
    public var undoLimit: Int?
    /// Whether a between-level interstitial may ever follow this mode (still subject to AdPolicy).
    public var interstitialEligible: Bool
}

/// Levels generated on the device: Daily, Endless, Zen and Speed.
/// Each is validated by the same solver before it is shown; if a candidate fails, the
/// next deterministic seed is tried, so every player gets the same Daily puzzle.
public enum ProceduralLevels {
    static let epoch: (Int, Int, Int) = (2026, 1, 1)

    /// Days since 2026-01-01 in UTC, so the Daily is the same puzzle worldwide.
    public static func dayNumber(for date: Date) -> Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let start = cal.date(from: DateComponents(year: epoch.0, month: epoch.1, day: epoch.2))!
        return cal.dateComponents([.day], from: start, to: date).day ?? 0
    }

    public static func dailyPlan(day: Int, catalog: Catalog = .shared) -> PlannedLevel {
        let envs = catalog.environments
        let seed = SeededRandom.derive(0xDA11_7C4A, UInt64(bitPattern: Int64(day)))
        var rng = SeededRandom(seed: seed)
        let env = envs[((day % envs.count) + envs.count) % envs.count].id
        var spec = GenerationSpec(environment: env, containerCount: 9 + rng.int(4))
        spec.trayCapacity = 6
        spec.activeSlots = 2 + rng.int(2)
        spec.burial = 55; spec.density = 55; spec.pileCount = 3 + rng.int(2)
        spec.compartments = rng.int(3); spec.categoryContainers = rng.int(2)
        spec.grimePercent = rng.chance(30) ? 20 : 0
        spec.capacityVariety = rng.chance(50)
        return PlannedLevel(id: "daily-\(day)", seed: seed, spec: spec, introduces: nil, targetScore: 44,
                            tolerance: 10, minCarefulWinRate: 40, minCasualWinRate: 0)
    }

    public static func endlessPlan(run: UInt64, index: Int, catalog: Catalog = .shared) -> PlannedLevel {
        let envs = catalog.environments
        let seed = SeededRandom.derive(run, UInt64(index))
        var rng = SeededRandom(seed: seed)
        let env = envs[rng.int(envs.count)].id
        let t = min(66, 18 + index * 2)
        var spec = GenerationSpec(environment: env, containerCount: min(16, 5 + index / 2))
        spec.trayCapacity = t < 30 ? 7 : (t < 48 ? 6 : 5)
        spec.activeSlots = t < 35 ? 3 : 2
        spec.burial = t * 3 / 2; spec.density = 30 + t / 2; spec.pileCount = 2 + rng.int(3)
        spec.compartments = rng.int(3); spec.categoryContainers = rng.chance(40) ? 1 : 0
        spec.materialContainers = index > 8 && rng.chance(30) ? 1 : 0
        spec.grimePercent = rng.chance(25) ? 20 : 0
        spec.capacityVariety = index > 5
        return PlannedLevel(id: "endless-\(run)-\(index)", seed: seed, spec: spec, introduces: nil, targetScore: t,
                            tolerance: 12, minCarefulWinRate: 30, minCasualWinRate: 0)
    }

    public static func zenPlan(seed: UInt64, catalog: Catalog = .shared) -> PlannedLevel {
        let envs = catalog.environments
        var rng = SeededRandom(seed: seed)
        var spec = GenerationSpec(environment: envs[rng.int(envs.count)].id, containerCount: 6 + rng.int(6))
        spec.trayCapacity = Level.unlimitedTray
        spec.activeSlots = 3; spec.burial = 30; spec.density = 45; spec.pileCount = 3
        spec.compartments = rng.int(2); spec.grimePercent = rng.chance(40) ? 30 : 0
        spec.stains = rng.chance(40) ? 3 : 0
        return PlannedLevel(id: "zen-\(seed)", seed: seed, spec: spec, introduces: nil, targetScore: 10,
                            tolerance: 100, minCarefulWinRate: 0, minCasualWinRate: 0)
    }

    public static func speedPlan(seed: UInt64, catalog: Catalog = .shared) -> PlannedLevel {
        let envs = catalog.environments
        var rng = SeededRandom(seed: seed)
        var spec = GenerationSpec(environment: envs[rng.int(envs.count)].id, containerCount: 7 + rng.int(4))
        spec.trayCapacity = 7; spec.activeSlots = 3; spec.burial = 25; spec.density = 40; spec.pileCount = 3
        return PlannedLevel(id: "speed-\(seed)", seed: seed, spec: spec, introduces: nil, targetScore: 20,
                            tolerance: 14, minCarefulWinRate: 70, minCasualWinRate: 0)
    }

    /// Seconds allowed in Speed mode: generous for careful play, tight for a record.
    public static func speedTimeLimit(for level: Level) -> Int {
        20 + level.pieces.count * 3
    }

    /// Builds a validated procedural level; returns nil only if every candidate failed.
    public static func make(_ plan: PlannedLevel, generator: LevelGenerator = LevelGenerator()) -> Level? {
        var gen = generator
        gen.solverBudget = 40_000
        return try? TunedBuilder(generator: gen).build(plan).level
    }
}
