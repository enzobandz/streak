import Foundation

/// App Store product identifiers. Configure identical ids in App Store Connect and in
/// App/Tuckaway/Resources/Tuckaway.storekit (local StoreKit testing).
public enum ProductID {
    public static let removeAds = "com.tuckaway.game.removeads"
    public static let grandTour = "com.tuckaway.game.pack.grandtour"
    public static let decorMidcentury = "com.tuckaway.game.decor.midcentury"
    public static let decorJapandi = "com.tuckaway.game.decor.japandi"
    public static let decorRoyal = "com.tuckaway.game.decor.royal"
    public static let lifetime = "com.tuckaway.game.lifetime"
    public static let coinsSmall = "com.tuckaway.game.coins.small"
    public static let coinsLarge = "com.tuckaway.game.coins.large"

    public static let nonConsumables = [removeAds, grandTour, decorMidcentury, decorJapandi, decorRoyal, lifetime]
    public static let consumables = [coinsSmall, coinsLarge]
    public static let all = nonConsumables + consumables

    /// Coins granted by consumables (shown in the store exactly as granted).
    public static let coinGrant: [String: Int] = [coinsSmall: 600, coinsLarge: 2000]

    /// What the lifetime bundle includes - every current non-consumable.
    public static let lifetimeIncludes = [removeAds, grandTour, decorMidcentury, decorJapandi, decorRoyal]
}

/// Permanent entitlements derived from verified, non-revoked transactions.
/// Pure value logic so it is unit-tested; StoreKit plumbing lives in the app (StoreService).
public struct EntitlementSet: Hashable, Codable, Sendable {
    public private(set) var owned: Set<String> = []

    public init(verifiedProductIDs: some Sequence<String> = [String]()) {
        for id in verifiedProductIDs where ProductID.nonConsumables.contains(id) { owned.insert(id) }
        if owned.contains(ProductID.lifetime) { owned.formUnion(ProductID.lifetimeIncludes) }
    }

    public func owns(_ product: String) -> Bool { owned.contains(product) }
    /// Forced (interstitial) ads are off. Rewarded ads remain available because they are opt-in.
    public var adFree: Bool { owns(ProductID.removeAds) }
    public func hasPack(_ pack: PackID) -> Bool { !pack.isPremium || owns(ProductID.grandTour) }
}

// MARK: - Advertising policy

/// Decides whether a forced (interstitial) ad may be shown. Interstitials are only ever
/// considered *between* levels, after a win, never during a puzzle.
public struct AdPolicy: Sendable {
    public var firstEligibleClassicLevel = 15
    public var minSecondsBetween: TimeInterval = 300
    public var minLevelsBetween = 4
    public var maxPerSession = 3
    public var maxPerDay = 8
    public var maxRewardedPerDay = 12

    public init() {}

    public struct Context: Sendable {
        public var entitlements: EntitlementSet
        public var online: Bool
        public var consentAllowsAds: Bool
        public var mode: GameMode
        public var wonLastLevel: Bool
        public var inPuzzle: Bool
        public var classicCleared: Int
        public var levelsSinceLastAd: Int
        public var secondsSinceLastAd: TimeInterval
        public var shownThisSession: Int
        public var shownToday: Int

        public init(entitlements: EntitlementSet, online: Bool, consentAllowsAds: Bool, mode: GameMode,
                    wonLastLevel: Bool, inPuzzle: Bool, classicCleared: Int, levelsSinceLastAd: Int,
                    secondsSinceLastAd: TimeInterval, shownThisSession: Int, shownToday: Int) {
            self.entitlements = entitlements; self.online = online; self.consentAllowsAds = consentAllowsAds
            self.mode = mode; self.wonLastLevel = wonLastLevel; self.inPuzzle = inPuzzle
            self.classicCleared = classicCleared; self.levelsSinceLastAd = levelsSinceLastAd
            self.secondsSinceLastAd = secondsSinceLastAd; self.shownThisSession = shownThisSession; self.shownToday = shownToday
        }
    }

    public enum Decision: Equatable, Sendable {
        case show
        case skip(String)
    }

    public func interstitial(_ c: Context) -> Decision {
        if c.entitlements.adFree { return .skip("ad-free purchase") }
        if c.inPuzzle { return .skip("never during a puzzle") }
        if !c.online { return .skip("offline") }
        if !c.consentAllowsAds { return .skip("no ad consent") }
        if !c.mode.rules.interstitialEligible { return .skip("mode is ad-free (\(c.mode.rawValue))") }
        if !c.wonLastLevel { return .skip("never right after a loss") }
        if c.classicCleared < firstEligibleClassicLevel { return .skip("new player grace period") }
        if c.levelsSinceLastAd < minLevelsBetween { return .skip("level spacing") }
        if c.secondsSinceLastAd < minSecondsBetween { return .skip("time spacing") }
        if c.shownThisSession >= maxPerSession { return .skip("session cap") }
        if c.shownToday >= maxPerDay { return .skip("daily cap") }
        return .show
    }

    /// Rewarded ads are always optional; the player taps a clearly labelled button.
    public func rewardedAvailable(online: Bool, consentAllowsAds: Bool, shownToday: Int) -> Bool {
        online && consentAllowsAds && shownToday < maxRewardedPerDay
    }
}

/// Clearly communicated, optional rewards for watching an ad.
public enum RewardedOffer: String, Codable, CaseIterable, Sendable {
    /// On the "tray full" screen: continue this level with one extra tray slot.
    case continueWithExtraSlot
    /// On the results screen: double this level's coins.
    case doubleCoins
    /// Anywhere hints are offered: one free hint.
    case freeHint
}
