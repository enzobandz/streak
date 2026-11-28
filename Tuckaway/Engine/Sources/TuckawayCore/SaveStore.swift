import Foundation

/// An unfinished level, stored as its reference plus the moves made. Because levels and
/// rules are deterministic, replaying the moves restores the exact position.
public struct SavedRun: Codable, Hashable, Sendable {
    public var ref: LevelRef
    public var moves: [Move]
    public var bonusTray: Int
    public var seconds: Int
    public var hintsUsed: Int
    public var boostersUsed: Int
    public var undosUsed: Int

    public init(ref: LevelRef, moves: [Move], bonusTray: Int, seconds: Int, hintsUsed: Int, boostersUsed: Int, undosUsed: Int) {
        self.ref = ref; self.moves = moves; self.bonusTray = bonusTray; self.seconds = seconds
        self.hintsUsed = hintsUsed; self.boostersUsed = boostersUsed; self.undosUsed = undosUsed
    }
}

public struct Settings: Codable, Hashable, Sendable {
    public var musicVolume: Double = 0.6
    public var effectsVolume: Double = 0.8
    public var ambienceOn = true
    public var hapticsLevel = 2            // 0 off, 1 light, 2 full
    public var reducedMotion: Bool? = nil  // nil = follow system setting
    public var mistakeShield = true
    public var patternsForColor = false    // colour-blind patterns on containers
    public var showNames = false           // always show object names under items
    public var largeText = false
    public var showStreaks = true
    public var analyticsEnabled = true
    public var language: String? = nil     // nil = system language
    public var silentMode = false
    public init() {}

    private enum CodingKeys: String, CodingKey {
        case musicVolume, effectsVolume, ambienceOn, hapticsLevel, reducedMotion, mistakeShield, patternsForColor
        case showNames, largeText, showStreaks, analyticsEnabled, language, silentMode
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = Settings()
        musicVolume = try c.decodeIfPresent(Double.self, forKey: .musicVolume) ?? d.musicVolume
        effectsVolume = try c.decodeIfPresent(Double.self, forKey: .effectsVolume) ?? d.effectsVolume
        ambienceOn = try c.decodeIfPresent(Bool.self, forKey: .ambienceOn) ?? d.ambienceOn
        hapticsLevel = try c.decodeIfPresent(Int.self, forKey: .hapticsLevel) ?? d.hapticsLevel
        reducedMotion = try c.decodeIfPresent(Bool.self, forKey: .reducedMotion)
        mistakeShield = try c.decodeIfPresent(Bool.self, forKey: .mistakeShield) ?? d.mistakeShield
        patternsForColor = try c.decodeIfPresent(Bool.self, forKey: .patternsForColor) ?? d.patternsForColor
        showNames = try c.decodeIfPresent(Bool.self, forKey: .showNames) ?? d.showNames
        largeText = try c.decodeIfPresent(Bool.self, forKey: .largeText) ?? d.largeText
        showStreaks = try c.decodeIfPresent(Bool.self, forKey: .showStreaks) ?? d.showStreaks
        analyticsEnabled = try c.decodeIfPresent(Bool.self, forKey: .analyticsEnabled) ?? d.analyticsEnabled
        language = try c.decodeIfPresent(String.self, forKey: .language)
        silentMode = try c.decodeIfPresent(Bool.self, forKey: .silentMode) ?? d.silentMode
    }
}

public struct SaveFile: Codable, Hashable, Sendable {
    public static let currentVersion = 1
    public var version = SaveFile.currentVersion
    public var profile = PlayerProfile()
    public var settings = Settings()
    public var run: SavedRun? = nil
    public var placementProgress: [String: [Int]] = [:]
    /// Cached verified entitlements so purchases work offline (re-verified with StoreKit on launch).
    public var cachedEntitlements = EntitlementSet()
    public var endlessRun: UInt64? = nil
    public var endlessIndex = 0
    /// StoreKit transaction ids of consumables already granted (prevents double grants).
    public var processedTransactions: Set<UInt64> = []
    public var analytics = LocalAnalytics()
    public var tutorialsSeen: Set<String> = []
    public var lastAdDay: Int? = nil
    public var adsShownToday = 0
    public var rewardedToday = 0
    public init() {}

    private enum CodingKeys: String, CodingKey {
        case version, profile, settings, run, placementProgress, cachedEntitlements, endlessRun, endlessIndex
        case processedTransactions, analytics, tutorialsSeen, lastAdDay, adsShownToday, rewardedToday
    }

    /// Tolerant decoding: fields added in later versions fall back to defaults, so an update
    /// never invalidates an existing save.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = SaveFile()
        version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 1
        profile = try c.decodeIfPresent(PlayerProfile.self, forKey: .profile) ?? d.profile
        settings = try c.decodeIfPresent(Settings.self, forKey: .settings) ?? d.settings
        run = try c.decodeIfPresent(SavedRun.self, forKey: .run)
        placementProgress = try c.decodeIfPresent([String: [Int]].self, forKey: .placementProgress) ?? [:]
        cachedEntitlements = try c.decodeIfPresent(EntitlementSet.self, forKey: .cachedEntitlements) ?? EntitlementSet()
        endlessRun = try c.decodeIfPresent(UInt64.self, forKey: .endlessRun)
        endlessIndex = try c.decodeIfPresent(Int.self, forKey: .endlessIndex) ?? 0
        processedTransactions = try c.decodeIfPresent(Set<UInt64>.self, forKey: .processedTransactions) ?? []
        analytics = try c.decodeIfPresent(LocalAnalytics.self, forKey: .analytics) ?? LocalAnalytics()
        tutorialsSeen = try c.decodeIfPresent(Set<String>.self, forKey: .tutorialsSeen) ?? []
        lastAdDay = try c.decodeIfPresent(Int.self, forKey: .lastAdDay)
        adsShownToday = try c.decodeIfPresent(Int.self, forKey: .adsShownToday) ?? 0
        rewardedToday = try c.decodeIfPresent(Int.self, forKey: .rewardedToday) ?? 0
    }
}

public enum SaveError: Error, Equatable {
    case corrupt, checksumMismatch, unsupportedVersion(Int)
}

/// Crash-safe persistence: atomic writes, a checksum to detect corruption, and the last
/// good save kept as a backup. Loading never throws away a save it can't read without first
/// trying the backup.
public final class SaveStore: @unchecked Sendable {
    public let directory: URL
    private let lock = NSLock()
    private var mainURL: URL { directory.appendingPathComponent("save.json") }
    private var backupURL: URL { directory.appendingPathComponent("save.backup.json") }

    public init(directory: URL) {
        self.directory = directory
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private struct Envelope: Codable {
        var checksum: String
        var payload: Data
    }

    static func encode(_ file: SaveFile) throws -> Data {
        let enc = JSONEncoder()
        enc.outputFormatting = [.sortedKeys]
        let payload = try enc.encode(file)
        let env = Envelope(checksum: String(StableHash.fnv1a(Array(payload)), radix: 16), payload: payload)
        return try enc.encode(env)
    }

    static func decode(_ data: Data) throws -> SaveFile {
        guard let env = try? JSONDecoder().decode(Envelope.self, from: data) else { throw SaveError.corrupt }
        guard String(StableHash.fnv1a(Array(env.payload)), radix: 16) == env.checksum else { throw SaveError.checksumMismatch }
        guard let file = try? JSONDecoder().decode(SaveFile.self, from: env.payload) else { throw SaveError.corrupt }
        guard file.version <= SaveFile.currentVersion else { throw SaveError.unsupportedVersion(file.version) }
        return migrate(file)
    }

    static func migrate(_ file: SaveFile) -> SaveFile {
        var f = file
        if f.version < SaveFile.currentVersion { f.version = SaveFile.currentVersion }
        return f
    }

    public enum LoadSource: Equatable { case main, backup, fresh }

    public func load() -> (SaveFile, LoadSource) {
        lock.lock(); defer { lock.unlock() }
        if let data = try? Data(contentsOf: mainURL), let file = try? Self.decode(data) { return (file, .main) }
        if let data = try? Data(contentsOf: backupURL), let file = try? Self.decode(data) { return (file, .backup) }
        return (SaveFile(), .fresh)
    }

    public func save(_ file: SaveFile) throws {
        lock.lock(); defer { lock.unlock() }
        let data = try Self.encode(file)
        // Keep the previous good save before replacing it.
        if let existing = try? Data(contentsOf: mainURL), (try? Self.decode(existing)) != nil {
            try existing.write(to: backupURL, options: .atomic)
        }
        try data.write(to: mainURL, options: .atomic)
    }

    public func wipe() {
        lock.lock(); defer { lock.unlock() }
        try? FileManager.default.removeItem(at: mainURL)
        try? FileManager.default.removeItem(at: backupURL)
    }
}
