import Foundation

/// Privacy-conscious analytics.
///
/// * No personal data: no names, emails, contacts, IDFA, precise location or free text.
/// * Events carry only game facts (level id, outcome, counts, durations, product ids).
/// * The install id is a random UUID created on device; it is never linked to an account.
/// * Players can turn analytics off in Settings; then nothing is recorded or sent.
/// * By default events are only aggregated on device (`LocalAnalytics`). Sending them
///   anywhere requires plugging in an `AnalyticsSink` (see Docs/ANALYTICS.md) and updating
///   the App Privacy answers accordingly.
public enum AnalyticsEvent: Hashable, Sendable {
    case sessionStart(day: Int)
    case sessionEnd(seconds: Int)
    case levelStart(ref: String, mode: GameMode)
    case levelEnd(ref: String, mode: GameMode, won: Bool, reason: LossReason?, seconds: Int, moves: Int, hints: Int, undos: Int)
    case levelAbandon(ref: String, mode: GameMode, seconds: Int, moves: Int)
    case hintUsed(ref: String)
    case boosterUsed(ref: String, booster: BoosterKind)
    case objectInspected(kind: String)
    case adShown(kind: String)
    case adRewarded(offer: RewardedOffer)
    case storeViewed
    case purchase(product: String)
    case restore(success: Bool)

    public var name: String {
        switch self {
        case .sessionStart: return "session_start"
        case .sessionEnd: return "session_end"
        case .levelStart: return "level_start"
        case .levelEnd: return "level_end"
        case .levelAbandon: return "level_abandon"
        case .hintUsed: return "hint_used"
        case .boosterUsed: return "booster_used"
        case .objectInspected: return "object_inspected"
        case .adShown: return "ad_shown"
        case .adRewarded: return "ad_rewarded"
        case .storeViewed: return "store_viewed"
        case .purchase: return "purchase"
        case .restore: return "restore"
        }
    }

    /// Flat, non-identifying parameters.
    public var parameters: [String: String] {
        switch self {
        case .sessionStart(let d): return ["day": "\(d)"]
        case .sessionEnd(let s): return ["seconds": "\(s)"]
        case .levelStart(let r, let m): return ["level": r, "mode": m.rawValue]
        case .levelEnd(let r, let m, let w, let reason, let s, let mv, let h, let u):
            return ["level": r, "mode": m.rawValue, "won": w ? "1" : "0", "reason": reason?.rawValue ?? "",
                    "seconds": "\(s)", "moves": "\(mv)", "hints": "\(h)", "undos": "\(u)"]
        case .levelAbandon(let r, let m, let s, let mv): return ["level": r, "mode": m.rawValue, "seconds": "\(s)", "moves": "\(mv)"]
        case .hintUsed(let r): return ["level": r]
        case .boosterUsed(let r, let b): return ["level": r, "booster": b.rawValue]
        case .objectInspected(let k): return ["kind": k]
        case .adShown(let k): return ["kind": k]
        case .adRewarded(let o): return ["offer": o.rawValue]
        case .storeViewed: return [:]
        case .purchase(let p): return ["product": p]
        case .restore(let s): return ["success": s ? "1" : "0"]
        }
    }
}

public protocol AnalyticsSink: Sendable {
    func send(name: String, parameters: [String: String], installID: String)
}

/// On-device aggregates used by the in-app "Your stats" screen and by developers in debug
/// builds to spot frustrating levels and confusing objects. Codable so it persists.
public struct LocalAnalytics: Codable, Hashable, Sendable {
    public var installID = UUID().uuidString
    public var installDay: Int? = nil
    public var activeDays: Set<Int> = []
    public var sessions = 0
    public var sessionSeconds = 0
    public var levelsCompletedThisSession = 0
    public var levelsPerSession: [Int] = []
    public var starts: [String: Int] = [:]
    public var wins: [String: Int] = [:]
    public var losses: [String: Int] = [:]
    public var abandons: [String: Int] = [:]
    public var hints: [String: Int] = [:]
    public var inspections: [String: Int] = [:]
    public var adsShown = 0
    public var rewardedWatched = 0
    public var storeViews = 0
    public var purchases = 0

    public init() {}

    public mutating func record(_ e: AnalyticsEvent) {
        switch e {
        case .sessionStart(let d):
            if installDay == nil { installDay = d }
            activeDays.insert(d)
            sessions += 1
            levelsCompletedThisSession = 0
        case .sessionEnd(let s):
            sessionSeconds += s
            levelsPerSession.append(levelsCompletedThisSession)
            if levelsPerSession.count > 200 { levelsPerSession.removeFirst(levelsPerSession.count - 200) }
        case .levelStart(let r, _): starts[r, default: 0] += 1
        case .levelEnd(let r, _, let won, _, _, _, _, _):
            if won { wins[r, default: 0] += 1; levelsCompletedThisSession += 1 } else { losses[r, default: 0] += 1 }
        case .levelAbandon(let r, _, _, _): abandons[r, default: 0] += 1
        case .hintUsed(let r): hints[r, default: 0] += 1
        case .objectInspected(let k): inspections[k, default: 0] += 1
        case .adShown: adsShown += 1
        case .adRewarded: rewardedWatched += 1
        case .storeViewed: storeViews += 1
        case .purchase: purchases += 1
        case .boosterUsed, .restore: break
        }
    }

    /// Whether this install returned on day N after install (N = 1, 7, 30).
    public func retained(day n: Int) -> Bool? {
        guard let first = installDay else { return nil }
        guard let last = activeDays.max(), last >= first + n else { return nil }
        return activeDays.contains(first + n)
    }

    public var averageSessionSeconds: Int { sessions == 0 ? 0 : sessionSeconds / sessions }

    /// Levels whose loss+abandon rate is high relative to starts - candidates for tuning.
    public func frustratingLevels(minStarts: Int = 5, threshold: Double = 0.6) -> [String] {
        starts.filter { $0.value >= minStarts }.compactMap { (k, s) in
            let bad = Double((losses[k] ?? 0) + (abandons[k] ?? 0)) / Double(s)
            return bad >= threshold ? k : nil
        }.sorted()
    }

    /// Objects players inspect most often - candidates for clearer artwork or names.
    public func mostInspected(limit: Int = 10) -> [String] {
        inspections.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }.prefix(limit).map { $0.key }
    }
}

/// Front door used by the app. Respects the player's opt-out.
public final class Analytics: @unchecked Sendable {
    private let lock = NSLock()
    public private(set) var local: LocalAnalytics
    public var enabled: Bool
    public var sink: AnalyticsSink?

    public init(local: LocalAnalytics = LocalAnalytics(), enabled: Bool = true, sink: AnalyticsSink? = nil) {
        self.local = local; self.enabled = enabled; self.sink = sink
    }

    public func log(_ e: AnalyticsEvent) {
        guard enabled else { return }
        lock.lock()
        local.record(e)
        let id = local.installID
        lock.unlock()
        sink?.send(name: e.name, parameters: e.parameters, installID: id)
    }
}
