import Foundation

// MARK: - Level results

/// Identifies what was played, so progress can be recorded and in-progress runs restored.
public enum LevelRef: Hashable, Codable, Sendable {
    case pack(PackID, index: Int)          // 0-based index into a shipped pack
    case daily(day: Int)
    case endless(run: UInt64, index: Int)
    case zen(seed: UInt64)
    case speed(seed: UInt64)

    public var mode: GameMode {
        switch self {
        case .pack(let p, _):
            switch p {
            case .classic, .grandTour: return .classic
            case .deepClean: return .deepClean
            case .closet: return .closet
            case .expert: return .expert
            }
        case .daily: return .daily
        case .endless: return .endless
        case .zen: return .zen
        case .speed: return .speed
        }
    }

    public var key: String {
        switch self {
        case .pack(let p, let i): return "\(p.rawValue):\(i)"
        case .daily(let d): return "daily:\(d)"
        case .endless(let r, let i): return "endless:\(r):\(i)"
        case .zen(let s): return "zen:\(s)"
        case .speed(let s): return "speed:\(s)"
        }
    }
}

public struct LevelResult: Hashable, Codable, Sendable {
    public var ref: LevelRef
    public var won: Bool
    public var lossReason: LossReason?
    public var moves: Int
    public var seconds: Int
    public var peakTray: Int
    public var trayCapacity: Int
    public var hintsUsed: Int
    public var boostersUsed: Int
    public var undosUsed: Int
    public var tier: DifficultyTier
    /// Objects tucked away, by kind id.
    public var collected: [String: Int]
    public var environment: String

    public init(ref: LevelRef, won: Bool, lossReason: LossReason? = nil, moves: Int, seconds: Int, peakTray: Int,
                trayCapacity: Int, hintsUsed: Int = 0, boostersUsed: Int = 0, undosUsed: Int = 0,
                tier: DifficultyTier, collected: [String: Int], environment: String) {
        self.ref = ref; self.won = won; self.lossReason = lossReason; self.moves = moves; self.seconds = seconds
        self.peakTray = peakTray; self.trayCapacity = trayCapacity; self.hintsUsed = hintsUsed
        self.boostersUsed = boostersUsed; self.undosUsed = undosUsed; self.tier = tier
        self.collected = collected; self.environment = environment
    }

    /// Stars are fully transparent and explained in the UI:
    /// 1 for finishing, +1 for never filling more than half the tray, +1 for no hints or boosters.
    public var stars: Int {
        guard won else { return 0 }
        if ref.mode == .zen { return 3 }
        var s = 1
        if trayCapacity >= Level.unlimitedTray || peakTray * 2 <= trayCapacity { s += 1 }
        if hintsUsed == 0 && boostersUsed == 0 { s += 1 }
        return s
    }
}

public enum BoosterKind: String, Codable, CaseIterable, Sendable, CodingKeyRepresentable, Identifiable {
    public var id: String { rawValue }
    /// +1 tray slot for the current level only (clearly labelled as temporary).
    case extraSlot
    /// Fills the leftmost open container with matching items from anywhere on the field.
    case magnet
}

// MARK: - Profile

public struct PlayerStats: Codable, Hashable, Sendable {
    public var levelsWon = 0
    public var levelsLost = 0
    public var itemsTucked = 0
    public var perfectLevels = 0
    public var zenSeconds = 0
    public var dailiesWon = 0
    public var expertWon = 0
    public var speedWon = 0
    public var endlessBest = 0
    public var placementsSolved = 0
    public var roomsDecorated = 0
    public var hintsUsed = 0
    public var undos = 0
    public var byMaterial: [String: Int] = [:]
    public var byCategory: [String: Int] = [:]
    public var playDays = 0
    public var totalSeconds = 0
    public init() {}
}

public struct Streak: Codable, Hashable, Sendable {
    public var current = 0
    public var best = 0
    public var lastDay: Int? = nil
    /// One automatic "rest day" per week keeps a streak alive - streaks should never feel like a chore.
    public var restDaysUsedWeek: Int? = nil

    public init() {}

    public mutating func record(day: Int) {
        guard lastDay != day else { return }
        if let last = lastDay {
            let gap = day - last
            let week = day / 7
            if gap == 1 {
                current += 1
            } else if gap == 2 && restDaysUsedWeek != week {
                restDaysUsedWeek = week
                current += 1
            } else {
                current = 1
            }
        } else {
            current = 1
        }
        best = max(best, current)
        lastDay = day
    }
}

public struct PlayerProfile: Codable, Hashable, Sendable {
    public var xp = 0
    public var coins = 150
    public var hints = 3
    public var boosters: [BoosterKind: Int] = [.extraSlot: 2, .magnet: 1]
    /// Highest classic level completed (1-based count of cleared levels).
    public var progress: [String: Int] = [:]
    public var stars: [String: Int] = [:]
    public var bestSeconds: [String: Int] = [:]
    public var discovered: Set<String> = []
    public var achievements: [String: Double] = [:]
    public var playStreak = Streak()
    public var dailyStreak = Streak()
    public var dailyResults: [Int: Int] = [:]     // day -> moves used in a win
    public var missions = MissionBoard()
    public var weekly = WeeklyChallenge()
    public var decor = DecorState()
    public var stats = PlayerStats()
    public var installDay: Int? = nil
    public var lastFreeHintDay: Int? = nil
    public var claimedMilestones: Set<String> = []

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case xp, coins, hints, boosters, progress, stars, bestSeconds, discovered, achievements, playStreak, dailyStreak
        case dailyResults, missions, weekly, decor, stats, installDay, lastFreeHintDay, claimedMilestones
    }

    /// Tolerant decoding so new fields never break older saves.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = PlayerProfile()
        xp = try c.decodeIfPresent(Int.self, forKey: .xp) ?? d.xp
        coins = try c.decodeIfPresent(Int.self, forKey: .coins) ?? d.coins
        hints = try c.decodeIfPresent(Int.self, forKey: .hints) ?? d.hints
        boosters = try c.decodeIfPresent([BoosterKind: Int].self, forKey: .boosters) ?? d.boosters
        progress = try c.decodeIfPresent([String: Int].self, forKey: .progress) ?? [:]
        stars = try c.decodeIfPresent([String: Int].self, forKey: .stars) ?? [:]
        bestSeconds = try c.decodeIfPresent([String: Int].self, forKey: .bestSeconds) ?? [:]
        discovered = try c.decodeIfPresent(Set<String>.self, forKey: .discovered) ?? []
        achievements = try c.decodeIfPresent([String: Double].self, forKey: .achievements) ?? [:]
        playStreak = try c.decodeIfPresent(Streak.self, forKey: .playStreak) ?? Streak()
        dailyStreak = try c.decodeIfPresent(Streak.self, forKey: .dailyStreak) ?? Streak()
        dailyResults = try c.decodeIfPresent([Int: Int].self, forKey: .dailyResults) ?? [:]
        missions = try c.decodeIfPresent(MissionBoard.self, forKey: .missions) ?? MissionBoard()
        weekly = try c.decodeIfPresent(WeeklyChallenge.self, forKey: .weekly) ?? WeeklyChallenge()
        decor = try c.decodeIfPresent(DecorState.self, forKey: .decor) ?? DecorState()
        stats = try c.decodeIfPresent(PlayerStats.self, forKey: .stats) ?? PlayerStats()
        installDay = try c.decodeIfPresent(Int.self, forKey: .installDay)
        lastFreeHintDay = try c.decodeIfPresent(Int.self, forKey: .lastFreeHintDay)
        claimedMilestones = try c.decodeIfPresent(Set<String>.self, forKey: .claimedMilestones) ?? []
    }

    public static let xpPerLevelBase = 120
    public static let xpPerLevelStep = 30

    /// Player level from total XP: level n needs base + step*(n-1) XP.
    public var playerLevel: Int { Self.level(forXP: xp).level }
    public static func level(forXP xp: Int) -> (level: Int, into: Int, needed: Int) {
        var lvl = 1, remaining = xp
        while true {
            let need = xpPerLevelBase + xpPerLevelStep * (lvl - 1)
            if remaining < need { return (lvl, remaining, need) }
            remaining -= need
            lvl += 1
        }
    }

    public func cleared(_ pack: PackID) -> Int { progress[pack.rawValue] ?? 0 }
    public var classicCleared: Int { cleared(.classic) }

    public func isUnlocked(_ mode: GameMode) -> Bool { classicCleared >= mode.unlockAtClassicLevel }

    /// Rooms whose first chapter (10 classic levels) is complete can be decorated.
    public func restoredRooms(catalog: Catalog = .shared) -> [String] {
        let chapters = classicCleared / 10
        return Array(catalog.environments.prefix(min(catalog.environments.count, chapters)).map { $0.id })
    }

    public func hasVisited(_ environment: String, catalog: Catalog = .shared) -> Bool {
        let order = catalog.environment(environment)?.order ?? Int.max
        return classicCleared >= order * 10
    }
}

/// What a finished level earned; shown on the results screen.
public struct RewardSummary: Hashable, Sendable {
    public var coins = 0
    public var xp = 0
    public var stars = 0
    public var previousBestStars = 0
    public var leveledUpTo: Int? = nil
    public var newAchievements: [String] = []
    public var completedMissions: [String] = []
    public var newDiscoveries: [String] = []
    public var milestoneRewards: [String] = []
    public var weeklyCompleted = false
}

public enum Economy {
    public static func coins(for r: LevelResult) -> Int {
        guard r.won else { return 0 }
        if r.ref.mode == .zen { return 5 }
        return 10 + 5 * r.tier.rawValue + (r.stars - 1) * 5
    }
    public static func xp(for r: LevelResult) -> Int {
        guard r.won else { return 5 }
        if r.ref.mode == .zen { return 10 }
        return 20 + 10 * r.tier.rawValue + r.stars * 5
    }
    public static let hintCost = 40
    public static let boosterCost: [BoosterKind: Int] = [.extraSlot: 90, .magnet: 120]
    public static let freeHintsPerDay = 3
    public static let missionReward = 30
    public static let weeklyReward = 250
}

extension PlayerProfile {
    /// Records a finished level and returns everything earned. Pure and deterministic.
    public mutating func record(_ r: LevelResult, day: Int, catalog: Catalog = .shared) -> RewardSummary {
        var summary = RewardSummary()
        if installDay == nil { installDay = day }
        let levelBefore = playerLevel
        stats.totalSeconds += max(0, r.seconds)
        if playStreak.lastDay != day { stats.playDays += 1 }
        playStreak.record(day: day)

        if r.won {
            stats.levelsWon += 1
            summary.stars = r.stars
            let key = r.ref.key
            summary.previousBestStars = stars[key] ?? 0
            // Only improvements on a replay earn rewards again, so grinding isn't needed or rewarded.
            let firstWin = stars[key] == nil
            stars[key] = max(stars[key] ?? 0, r.stars)
            if r.seconds > 0 { bestSeconds[key] = min(bestSeconds[key] ?? Int.max, r.seconds) }
            if case .pack(let pack, let index) = r.ref, index + 1 > cleared(pack) { progress[pack.rawValue] = index + 1 }
            summary.coins = firstWin ? Economy.coins(for: r) : max(0, (r.stars - summary.previousBestStars) * 5)
            summary.xp = firstWin ? Economy.xp(for: r) : 10
            if r.stars == 3 && r.ref.mode != .zen { stats.perfectLevels += 1 }
            switch r.ref.mode {
            case .daily:
                if case .daily(let d) = r.ref {
                    if dailyResults[d] == nil { stats.dailiesWon += 1 }
                    dailyResults[d] = min(dailyResults[d] ?? Int.max, r.moves)
                    dailyStreak.record(day: d)
                }
            case .expert: stats.expertWon += 1
            case .speed: stats.speedWon += 1
            case .endless:
                if case .endless(_, let i) = r.ref { stats.endlessBest = max(stats.endlessBest, i + 1) }
            case .zen: stats.zenSeconds += r.seconds
            default: break
            }
            for (kind, count) in r.collected.sorted(by: { $0.key < $1.key }) {
                stats.itemsTucked += count
                if let info = catalog.kind(kind) {
                    stats.byMaterial[info.material, default: 0] += count
                    stats.byCategory[info.category, default: 0] += count
                }
                if discovered.insert(kind).inserted { summary.newDiscoveries.append(kind) }
            }
        } else {
            stats.levelsLost += 1
            summary.xp = Economy.xp(for: r)
        }
        stats.hintsUsed += r.hintsUsed
        stats.undos += r.undosUsed

        summary.completedMissions = missions.progress(with: r, day: day, catalog: catalog)
        summary.coins += summary.completedMissions.count * Economy.missionReward
        if weekly.progress(with: r, day: day) {
            summary.weeklyCompleted = true
            summary.coins += Economy.weeklyReward
        }
        for milestone in Milestones.all where !claimedMilestones.contains(milestone.id) && milestone.reached(self) {
            claimedMilestones.insert(milestone.id)
            summary.coins += milestone.coins
            summary.milestoneRewards.append(milestone.id)
            if let decor = milestone.decorStyle { self.decor.ownedStyles.insert(decor) }
        }
        coins += summary.coins
        xp += summary.xp
        if playerLevel > levelBefore {
            summary.leveledUpTo = playerLevel
            hints += 1 // a small, honest level-up gift
        }
        summary.newAchievements = Achievements.evaluate(&self)
        return summary
    }

    /// Daily free hints (non-cumulative top-up to 3).
    public mutating func refillFreeHints(day: Int) {
        guard lastFreeHintDay != day else { return }
        lastFreeHintDay = day
        hints = max(hints, Economy.freeHintsPerDay)
    }

    public mutating func spend(_ amount: Int) -> Bool {
        guard amount >= 0, coins >= amount else { return false }
        coins -= amount
        return true
    }

    public mutating func buyBooster(_ b: BoosterKind) -> Bool {
        guard let cost = Economy.boosterCost[b], spend(cost) else { return false }
        boosters[b, default: 0] += 1
        return true
    }

    public mutating func buyHint() -> Bool {
        guard spend(Economy.hintCost) else { return false }
        hints += 1
        return true
    }
}

// MARK: - Missions

public struct Mission: Codable, Hashable, Sendable, Identifiable {
    public enum Goal: Codable, Hashable, Sendable {
        case winLevels(Int)
        case tuckMaterial(String, Int)
        case tuckCategory(String, Int)
        case perfectLevels(Int)
        case playMode(GameMode)
        case winWithoutTray
        case winDaily
    }
    public var id: String
    public var goal: Goal
    public var progress: Int = 0
    public var done: Bool = false

    public var target: Int {
        switch goal {
        case .winLevels(let n), .tuckMaterial(_, let n), .tuckCategory(_, let n), .perfectLevels(let n): return n
        case .playMode, .winWithoutTray, .winDaily: return 1
        }
    }
}

public struct MissionBoard: Codable, Hashable, Sendable {
    public var day: Int? = nil
    public var missions: [Mission] = []
    public init() {}

    /// Three missions per day, chosen deterministically from the day number.
    public static func missions(for day: Int, catalog: Catalog = .shared) -> [Mission] {
        var rng = SeededRandom(seed: SeededRandom.derive(0x3155_10, UInt64(bitPattern: Int64(day))))
        let materials = ["glass", "metal", "fabric", "paper", "wood", "ceramic", "plastic"]
        let categories = ["fruit", "baked", "drinkware", "toy", "stationery", "footwear", "plant", "tool"]
        var pool: [Mission.Goal] = [
            .winLevels(3 + rng.int(3)), .tuckMaterial(rng.pick(materials), 15 + 5 * rng.int(3)),
            .tuckCategory(rng.pick(categories), 9 + 3 * rng.int(3)), .perfectLevels(2),
            .playMode(rng.pick([.zen, .deepClean, .perfectPlacement, .endless])), .winWithoutTray, .winDaily,
        ]
        rng.shuffle(&pool)
        return pool.prefix(3).enumerated().map { Mission(id: "m\(day)-\($0.offset)", goal: $0.element) }
    }

    public mutating func ensure(day: Int, catalog: Catalog = .shared) {
        if self.day != day { self.day = day; missions = Self.missions(for: day, catalog: catalog) }
    }

    /// Updates progress; returns ids of missions completed by this result.
    public mutating func progress(with r: LevelResult, day: Int, catalog: Catalog = .shared) -> [String] {
        ensure(day: day, catalog: catalog)
        var completed: [String] = []
        for i in missions.indices where !missions[i].done {
            var inc = 0
            switch missions[i].goal {
            case .winLevels: inc = r.won ? 1 : 0
            case .tuckMaterial(let m, _):
                inc = r.won ? r.collected.filter { catalog.kind($0.key)?.material == m }.map { $0.value }.reduce(0, +) : 0
            case .tuckCategory(let c, _):
                inc = r.won ? r.collected.filter { catalog.kind($0.key)?.category == c }.map { $0.value }.reduce(0, +) : 0
            case .perfectLevels: inc = r.won && r.stars == 3 ? 1 : 0
            case .playMode(let m): inc = r.ref.mode == m ? 1 : 0
            case .winWithoutTray: inc = r.won && r.peakTray == 0 ? 1 : 0
            case .winDaily: inc = r.won && r.ref.mode == .daily ? 1 : 0
            }
            missions[i].progress = min(missions[i].target, missions[i].progress + inc)
            if missions[i].progress >= missions[i].target {
                missions[i].done = true
                completed.append(missions[i].id)
            }
        }
        return completed
    }

    /// Records a Perfect Placement solve (not a LevelResult).
    public mutating func recordPlacement(day: Int) -> [String] {
        ensure(day: day)
        var completed: [String] = []
        for i in missions.indices where !missions[i].done {
            if case .playMode(.perfectPlacement) = missions[i].goal {
                missions[i].progress = 1; missions[i].done = true; completed.append(missions[i].id)
            }
        }
        return completed
    }
}

public struct WeeklyChallenge: Codable, Hashable, Sendable {
    public var week: Int? = nil
    public var wins = 0
    public var stars = 0
    public var done = false
    public static let targetWins = 25
    public static let targetStars = 60
    public init() {}

    public mutating func progress(with r: LevelResult, day: Int) -> Bool {
        let w = day / 7
        if week != w { week = w; wins = 0; stars = 0; done = false }
        guard r.won, !done else { return false }
        wins += 1
        stars += r.stars
        if wins >= Self.targetWins && stars >= Self.targetStars { done = true; return true }
        return false
    }
}

// MARK: - Collection milestones

public struct Milestone: Sendable {
    public let id: String
    public let coins: Int
    public let decorStyle: String?
    public let reached: @Sendable (PlayerProfile) -> Bool
}

public enum Milestones {
    public static let all: [Milestone] = {
        var m: [Milestone] = []
        for n in [25, 50, 100, 150, 200, 250] {
            m.append(Milestone(id: "discover\(n)", coins: n * 2, decorStyle: n == 100 ? "botanical" : (n == 250 ? "gilded" : nil)) {
                $0.discovered.count >= n
            })
        }
        for n in [10, 50, 100, 250, 500, 1000] {
            m.append(Milestone(id: "classic\(n)", coins: n, decorStyle: n == 50 ? "scandi" : nil) { $0.classicCleared >= n })
        }
        return m
    }()
}

// MARK: - Seasons

/// Seasonal collections recur every year (nothing is lost forever, so there is no FOMO pressure).
public struct Season: Sendable, Hashable {
    public let id: String
    public let startMonth: Int, startDay: Int, endMonth: Int, endDay: Int
    public let decorStyle: String
    public let environment: String

    public static let all: [Season] = [
        Season(id: "winter_holidays", startMonth: 12, startDay: 1, endMonth: 1, endDay: 6, decorStyle: "festive", environment: "holiday_room"),
        Season(id: "spring_bloom", startMonth: 3, startDay: 20, endMonth: 5, endDay: 31, decorStyle: "botanical", environment: "flower_shop"),
        Season(id: "summer_shore", startMonth: 6, startDay: 15, endMonth: 8, endDay: 31, decorStyle: "coastal", environment: "beach_house"),
        Season(id: "autumn_harvest", startMonth: 9, startDay: 15, endMonth: 11, endDay: 30, decorStyle: "cottage", environment: "farmers_market"),
    ]

    public func contains(month: Int, day: Int) -> Bool {
        let v = month * 100 + day, s = startMonth * 100 + startDay, e = endMonth * 100 + endDay
        return s <= e ? (v >= s && v <= e) : (v >= s || v <= e)
    }

    public static func active(on date: Date, calendar: Calendar = .current) -> Season? {
        let c = calendar.dateComponents([.month, .day], from: date)
        return all.first { $0.contains(month: c.month ?? 1, day: c.day ?? 1) }
    }
}
