import Foundation

public struct AchievementInfo: Sendable, Identifiable {
    public let id: String
    /// Game Center achievement identifier (configure the same id in App Store Connect).
    public var gameCenterID: String { "tuckaway.ach." + id }
    public let points: Int
    public let check: @Sendable (PlayerProfile) -> Bool
}

public enum Achievements {
    public static let all: [AchievementInfo] = {
        var a: [AchievementInfo] = []
        func add(_ id: String, _ points: Int, _ check: @escaping @Sendable (PlayerProfile) -> Bool) {
            a.append(AchievementInfo(id: id, points: points, check: check))
        }
        add("first_tuck", 5) { $0.stats.levelsWon >= 1 }
        for n in [10, 50, 100, 250, 500, 1000] { add("classic_\(n)", n >= 500 ? 50 : 10 + n / 20) { $0.classicCleared >= n } }
        for n in [100, 1000, 5000, 20000] { add("items_\(n)", 10 + n / 500) { $0.stats.itemsTucked >= n } }
        for n in [10, 50, 200] { add("perfect_\(n)", 10 + n / 10) { $0.stats.perfectLevels >= n } }
        add("all_rooms", 50) { $0.classicCleared >= Catalog.shared.environments.count * 10 }
        add("first_drawer", 5) { $0.classicCleared >= 12 }
        add("daily_first", 5) { $0.stats.dailiesWon >= 1 }
        for n in [7, 30] { add("daily_streak_\(n)", n) { $0.dailyStreak.best >= n } }
        add("daily_25", 25) { $0.stats.dailiesWon >= 25 }
        add("zen_30min", 10) { $0.stats.zenSeconds >= 30 * 60 }
        add("expert_10", 25) { $0.stats.expertWon >= 10 }
        add("expert_100", 50) { $0.stats.expertWon >= 100 }
        add("speed_10", 15) { $0.stats.speedWon >= 10 }
        add("endless_10", 15) { $0.stats.endlessBest >= 10 }
        add("endless_30", 30) { $0.stats.endlessBest >= 30 }
        add("placement_10", 15) { $0.stats.placementsSolved >= 10 }
        add("placement_100", 40) { $0.stats.placementsSolved >= 100 }
        add("decorate_first", 10) { $0.stats.roomsDecorated >= 1 }
        add("decorate_10", 30) { $0.stats.roomsDecorated >= 10 }
        add("discover_100", 20) { $0.discovered.count >= 100 }
        add("discover_all", 60) { $0.discovered.count >= Catalog.shared.kinds.count }
        for m in ["glass", "fabric", "wood", "metal", "ceramic", "paper"] {
            add("material_\(m)_250", 15) { ($0.stats.byMaterial[m] ?? 0) >= 250 }
        }
        add("player_level_10", 10) { $0.playerLevel >= 10 }
        add("player_level_50", 40) { $0.playerLevel >= 50 }
        return a
    }()

    /// Unlocks any newly earned achievements; returns their ids.
    public static func evaluate(_ profile: inout PlayerProfile, now: Date = Date()) -> [String] {
        var unlocked: [String] = []
        for a in all where profile.achievements[a.id] == nil && a.check(profile) {
            profile.achievements[a.id] = now.timeIntervalSince1970
            unlocked.append(a.id)
        }
        return unlocked
    }
}
