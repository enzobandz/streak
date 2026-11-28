import Foundation
import TuckawayCore

/// Localisation helpers. UI strings live in Localizable.xcstrings (String Catalog); object,
/// category, material and room names come from the shared content catalog so they are
/// identical in-game, in the Collection and in VoiceOver.
enum L10n {
    /// The language the app is actually running in (respects the per-app language set in
    /// the iOS Settings app).
    static var language: String {
        Bundle.main.preferredLocalizations.first ?? Locale.preferredLanguages.first ?? "en"
    }

    static func kind(_ id: String) -> String {
        guard let k = Catalog.shared.kind(id) else { return id }
        return Catalog.localized(k.names, language: language)
    }

    static func category(_ id: String) -> String {
        guard let c = Catalog.shared.category(id) else { return id }
        return Catalog.localized(c.names, language: language)
    }

    static func material(_ id: String) -> String {
        guard let m = Catalog.shared.material(id) else { return id }
        return Catalog.localized(m.names, language: language)
    }

    static func room(_ id: String) -> String {
        guard let e = Catalog.shared.environment(id) else { return id }
        return Catalog.localized(e.names, language: language)
    }

    /// Spoken/visible description of what a container wants.
    static func rule(_ rule: ContainerRule, capacity: Int) -> String {
        switch rule {
        case .kind(let k): return String(localized: "\(capacity) × \(kind(k))")
        case .category(let c): return String(localized: "Any \(category(c))")
        case .material(let m): return String(localized: "Anything \(material(m))")
        case .set(let cats):
            let list = cats.map { category($0) }.joined(separator: ", ")
            return String(localized: "One of each: \(list)")
        }
    }

    static func mode(_ m: GameMode) -> String {
        switch m {
        case .classic: return String(localized: "Classic")
        case .zen: return String(localized: "Zen")
        case .deepClean: return String(localized: "Deep Clean")
        case .closet: return String(localized: "Closet Makeover")
        case .perfectPlacement: return String(localized: "Perfect Placement")
        case .daily: return String(localized: "Daily Challenge")
        case .endless: return String(localized: "Endless")
        case .makeover: return String(localized: "Room Makeover")
        case .expert: return String(localized: "Expert")
        case .speed: return String(localized: "Speed Tidy")
        }
    }

    static func modeBlurb(_ m: GameMode) -> String {
        switch m {
        case .classic: return String(localized: "1,000 rooms to tidy, gently getting trickier.")
        case .zen: return String(localized: "No timer, no tray limit, no losing. Just tidy.")
        case .deepClean: return String(localized: "Wipe, scrub and restore the messiest rooms.")
        case .closet: return String(localized: "Fold, pair and pack outfits into place.")
        case .perfectPlacement: return String(localized: "Arrange shelves until every rule is happy.")
        case .daily: return String(localized: "One new puzzle a day, the same for everyone.")
        case .endless: return String(localized: "Fresh puzzles forever. How far can you go?")
        case .makeover: return String(localized: "Decorate the rooms you've restored.")
        case .expert: return String(localized: "Tight trays and deep piles for planners.")
        case .speed: return String(localized: "Beat the clock. Optional and just for fun.")
        }
    }

    static func modeSymbol(_ m: GameMode) -> String {
        switch m {
        case .classic: return "house.fill"
        case .zen: return "leaf.fill"
        case .deepClean: return "sparkles"
        case .closet: return "tshirt.fill"
        case .perfectPlacement: return "square.grid.3x3.fill"
        case .daily: return "calendar"
        case .endless: return "infinity"
        case .makeover: return "paintbrush.fill"
        case .expert: return "brain.head.profile"
        case .speed: return "stopwatch.fill"
        }
    }

    static func mechanic(_ m: Mechanic) -> (title: String, body: String) {
        switch m {
        case .tapToTuck: return (String(localized: "Tap to tuck"), String(localized: "Tap an item and it flies into the basket that wants it."))
        case .tray: return (String(localized: "The holding tray"), String(localized: "Items with no basket yet wait in the tray. They hop into their basket as soon as it arrives. If the tray is full and nothing fits, the room can't be finished."))
        case .layers: return (String(localized: "Piles"), String(localized: "Shaded items are underneath something. Clear what's on top first."))
        case .nextUp: return (String(localized: "Next up"), String(localized: "The small baskets on the right show what's coming next. Plan ahead!"))
        case .drawers: return (String(localized: "Drawers and cabinets"), String(localized: "Tap furniture to open it. It's free, but anything resting on it has to go first."))
        case .categoryBins: return (String(localized: "Any-item baskets"), String(localized: "Some baskets take any item of a kind, like any fruit. Drag an item onto a basket to choose exactly where it goes."))
        case .grime: return (String(localized: "Deep clean"), String(localized: "Dusty items need a quick wipe: tap once to clean, again to tuck."))
        case .materialBins: return (String(localized: "Material bins"), String(localized: "Bins with a material badge take anything clearly made of that material."))
        case .capacities: return (String(localized: "Different sizes"), String(localized: "Baskets can hold 2, 3 or 4 items. The dots show how many."))
        case .outfitSets: return (String(localized: "One of each"), String(localized: "Set boxes want exactly one item from each listed group."))
        case .peek: return (String(localized: "Peek"), String(localized: "Touch and hold the room to see what's hidden underneath."))
        }
    }
}
