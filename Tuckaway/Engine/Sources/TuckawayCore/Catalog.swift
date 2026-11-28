import Foundation

/// Localised names keyed by BCP-47 language code ("en", "pt-BR", "zh-Hans", ...).
public typealias LocalizedNames = [String: String]

public struct MaterialInfo: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let names: LocalizedNames
    /// Whether "Anything <material>" bins may use this material.
    public let binnable: Bool
    /// Sound family the audio engine plays for items of this material.
    public let sound: String
}

public struct CategoryInfo: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let names: LocalizedNames
}

/// A collectible object type, e.g. "mug". Pieces in a level are instances of kinds.
public struct KindInfo: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let category: String
    public let material: String
    /// False when the object is visibly made of several materials; such kinds never
    /// count towards a material bin, so a player never has to guess.
    public let materialBinnable: Bool
    /// 1 small, 2 medium, 3 large.
    public let size: Int
    public let names: LocalizedNames

    /// Footprint radius in level units (the play field is 1000 x 1000 units).
    public var radius: Int { [0, 46, 58, 70][max(1, min(3, size))] }
}

public struct Palette: Codable, Hashable, Sendable {
    public let wall: String, floor: String, accent: String, light: String
}

public struct EnvironmentInfo: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let order: Int
    public let names: LocalizedNames
    public let kinds: [String]
    public let palette: Palette
    public let tags: [String]
}

/// The immutable content catalog shared by engine, art pipeline and app.
public final class Catalog: @unchecked Sendable {
    public let version: Int
    public let languages: [String]
    public let materials: [MaterialInfo]
    public let categories: [CategoryInfo]
    public let kinds: [KindInfo]
    public let environments: [EnvironmentInfo]

    private let kindIndex: [String: Int]
    private let categoryIndex: [String: Int]
    private let materialIndex: [String: Int]
    private let environmentIndex: [String: Int]

    private struct Payload: Codable {
        let version: Int
        let languages: [String]
        let materials: [MaterialInfo]
        let categories: [CategoryInfo]
        let kinds: [KindInfo]
        let environments: [EnvironmentInfo]
    }

    public init(data: Data) throws {
        let p = try JSONDecoder().decode(Payload.self, from: data)
        version = p.version
        languages = p.languages
        materials = p.materials
        categories = p.categories
        kinds = p.kinds
        environments = p.environments.sorted { $0.order < $1.order }
        kindIndex = Dictionary(uniqueKeysWithValues: kinds.enumerated().map { ($1.id, $0) })
        categoryIndex = Dictionary(uniqueKeysWithValues: categories.enumerated().map { ($1.id, $0) })
        materialIndex = Dictionary(uniqueKeysWithValues: materials.enumerated().map { ($1.id, $0) })
        environmentIndex = Dictionary(uniqueKeysWithValues: environments.enumerated().map { ($1.id, $0) })
    }

    /// The catalog bundled with the engine.
    public static let shared: Catalog = {
        guard let url = Bundle.module.url(forResource: "catalog", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? Catalog(data: data) else {
            fatalError("TuckawayCore: bundled catalog.json is missing or invalid")
        }
        return catalog
    }()

    public func kind(_ id: String) -> KindInfo? { kindIndex[id].map { kinds[$0] } }
    public func category(_ id: String) -> CategoryInfo? { categoryIndex[id].map { categories[$0] } }
    public func material(_ id: String) -> MaterialInfo? { materialIndex[id].map { materials[$0] } }
    public func environment(_ id: String) -> EnvironmentInfo? { environmentIndex[id].map { environments[$0] } }

    /// Kinds of the environment, in catalog order.
    public func kinds(in environment: EnvironmentInfo) -> [KindInfo] {
        environment.kinds.compactMap { kind($0) }
    }

    /// Best-matching localised name: exact code, then language prefix, then English.
    public static func localized(_ names: LocalizedNames, language: String) -> String {
        if let v = names[language] { return v }
        let base = language.split(separator: "-").first.map(String.init) ?? language
        if base == "zh" {
            let traditional = language.contains("Hant") || language.contains("TW") || language.contains("HK")
            if let v = names[traditional ? "zh-Hant" : "zh-Hans"] { return v }
        }
        if base == "pt", let v = names["pt-BR"] { return v }
        if let v = names[base] { return v }
        return names["en"] ?? ""
    }
}
