import Foundation

/// Room Makeover: after a room's chapter is complete the player decorates it with
/// earned (or purchased cosmetic) decor. Every room has the same five decor spots, and
/// each decor style is drawn to suit all of them, tinted by the room's palette.
public enum DecorSpot: String, Codable, CaseIterable, Sendable {
    case wallArt = "wall_art", rug, lamp, plant, shelf
}

public struct DecorStyle: Sendable, Hashable, Identifiable {
    public let id: String
    public let cost: Int
    /// Product that unlocks it (nil = earned with coins / milestones / seasons).
    public let productID: String?
    /// Only purchasable with coins while its season is active (it returns every year).
    public let seasonal: Bool

    public static let all: [DecorStyle] = [
        DecorStyle(id: "classic", cost: 0, productID: nil, seasonal: false),
        DecorStyle(id: "cottage", cost: 120, productID: nil, seasonal: false),
        DecorStyle(id: "modern", cost: 160, productID: nil, seasonal: false),
        DecorStyle(id: "scandi", cost: 200, productID: nil, seasonal: false),
        DecorStyle(id: "botanical", cost: 220, productID: nil, seasonal: false),
        DecorStyle(id: "festive", cost: 150, productID: nil, seasonal: true),
        DecorStyle(id: "coastal", cost: 150, productID: nil, seasonal: true),
        DecorStyle(id: "gilded", cost: 400, productID: nil, seasonal: false),
        DecorStyle(id: "midcentury", cost: 0, productID: ProductID.decorMidcentury, seasonal: false),
        DecorStyle(id: "japandi", cost: 0, productID: ProductID.decorJapandi, seasonal: false),
        DecorStyle(id: "royal", cost: 0, productID: ProductID.decorRoyal, seasonal: false),
    ]

    public static func style(_ id: String) -> DecorStyle? { all.first { $0.id == id } }
}

public struct DecorState: Codable, Hashable, Sendable {
    /// environment id -> spot -> style id
    public var placements: [String: [String: String]] = [:]
    /// Styles unlocked for every room once bought/earned.
    public var ownedStyles: Set<String> = ["classic"]
    public init() {}

    public func style(at spot: DecorSpot, in environment: String) -> String? {
        placements[environment]?[spot.rawValue]
    }

    public func decoratedRooms() -> Int {
        placements.values.filter { $0.count == DecorSpot.allCases.count }.count
    }
}

public enum MakeoverError: Error, Equatable {
    case roomNotRestored, styleLocked, notEnoughCoins, unknownStyle, outOfSeason
}

extension PlayerProfile {
    public func canUse(style: String, entitlements: EntitlementSet) -> Bool {
        guard let s = DecorStyle.style(style) else { return false }
        if let product = s.productID { return entitlements.owns(product) }
        return decor.ownedStyles.contains(style)
    }

    /// Unlocks a coin-priced style for all rooms.
    public mutating func unlockStyle(_ id: String, now: Date = Date(), calendar: Calendar = .current) throws {
        guard let s = DecorStyle.style(id), s.productID == nil else { throw MakeoverError.unknownStyle }
        guard !decor.ownedStyles.contains(id) else { return }
        if s.seasonal && Season.active(on: now, calendar: calendar)?.decorStyle != id { throw MakeoverError.outOfSeason }
        guard spend(s.cost) else { throw MakeoverError.notEnoughCoins }
        decor.ownedStyles.insert(id)
    }

    /// Places a style in a spot of a restored room. Returns ids of new achievements.
    @discardableResult
    public mutating func place(style: String, spot: DecorSpot, in environment: String,
                               entitlements: EntitlementSet, catalog: Catalog = .shared) throws -> [String] {
        guard restoredRooms(catalog: catalog).contains(environment) else { throw MakeoverError.roomNotRestored }
        guard canUse(style: style, entitlements: entitlements) else { throw MakeoverError.styleLocked }
        decor.placements[environment, default: [:]][spot.rawValue] = style
        stats.roomsDecorated = decor.decoratedRooms()
        return Achievements.evaluate(&self)
    }
}
