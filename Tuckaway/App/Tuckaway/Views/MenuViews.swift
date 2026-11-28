import SwiftUI
import StoreKit
import TuckawayCore

// MARK: - Collection (object encyclopedia + inspector)

struct CollectionView: View {
    @Environment(AppModel.self) private var app
    @State private var inspecting: KindInfo?
    @State private var query = ""

    var body: some View {
        let envs = Catalog.shared.environments
        ZStack {
            MenuBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("\(app.profile.discovered.count) of \(Catalog.shared.kinds.count) objects discovered")
                        .font(Theme.body(.subheadline)).foregroundStyle(Theme.inkSoft)
                    ForEach(envs) { env in
                        let kinds = Catalog.shared.kinds(in: env).filter { query.isEmpty || L10n.kind($0.id).localizedCaseInsensitiveContains(query) }
                        if !kinds.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(L10n.room(env.id)).font(Theme.body(.headline)).foregroundStyle(Theme.ink)
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 10) {
                                    ForEach(kinds) { k in
                                        let found = app.profile.discovered.contains(k.id)
                                        Button { inspecting = k; app.analytics.log(.objectInspected(kind: k.id)) } label: {
                                            VStack(spacing: 4) {
                                                Image("obj_\(k.id)").resizable().scaledToFit().frame(width: 52, height: 52)
                                                    .saturation(found ? 1 : 0).opacity(found ? 1 : 0.45)
                                                Text(L10n.kind(k.id)).font(.caption2).lineLimit(2).multilineTextAlignment(.center)
                                                    .foregroundStyle(Theme.ink)
                                            }
                                            .frame(maxWidth: .infinity, minHeight: 92)
                                            .background(RoundedRectangle(cornerRadius: 14).fill(Theme.cream))
                                        }
                                        .accessibilityLabel(Text(L10n.kind(k.id)))
                                        .accessibilityValue(Text(found ? String(localized: "Discovered") : String(localized: "Not yet found")))
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .searchable(text: $query)
        .navigationTitle(Text("Collection"))
        .sheet(item: $inspecting) { k in ObjectInspector(kind: k) }
    }
}

/// Look at any object up close, with its name, category and material in plain words.
struct ObjectInspector: View {
    let kind: KindInfo
    @State private var angle: Double = 0

    var body: some View {
        VStack(spacing: 16) {
            Image("obj_\(kind.id)").resizable().scaledToFit().frame(width: 220, height: 220)
                .rotationEffect(.degrees(angle))
                .gesture(RotationGesture().onChanged { angle = $0.degrees })
                .accessibilityHidden(true)
            Text(L10n.kind(kind.id)).font(Theme.title(.title)).foregroundStyle(Theme.ink)
            HStack(spacing: 10) {
                Label(L10n.category(kind.category), systemImage: "square.grid.2x2").padding(8).background(Capsule().fill(Theme.paper))
                Label(L10n.material(kind.material), systemImage: "cube").padding(8).background(Capsule().fill(Theme.paper))
            }
            .font(Theme.body(.subheadline))
            if !kind.materialBinnable {
                Text("Made of mixed materials, so it never goes into a material bin.").font(.footnote).foregroundStyle(Theme.inkSoft).multilineTextAlignment(.center)
            }
            if L10n.language.hasPrefix("en") == false, let en = kind.names["en"] {
                Text("English: \(en)").font(.footnote).foregroundStyle(Theme.inkSoft)
            }
        }
        .padding(28)
        .presentationDetents([.medium, .large])
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Makeover

struct MakeoverView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        let restored = app.profile.restoredRooms()
        ZStack {
            MenuBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Every 10 levels restores a room. Decorate it with styles you earn in play.")
                        .font(Theme.body(.subheadline)).foregroundStyle(Theme.inkSoft)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(Catalog.shared.environments) { env in
                            let open = restored.contains(env.id)
                            Button { app.path.append(.makeoverRoom(env.id)) } label: {
                                ZStack(alignment: .bottomLeading) {
                                    Image("room_\(env.id)").resizable().scaledToFill().frame(height: 150).clipped()
                                        .saturation(open ? 1 : 0).opacity(open ? 1 : 0.5)
                                    Text(L10n.room(env.id)).font(Theme.body(.caption)).padding(6)
                                        .background(Capsule().fill(Theme.cream.opacity(0.9))).padding(6)
                                    if !open { Image(systemName: "lock.fill").padding(8).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing) }
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .disabled(!open)
                            .foregroundStyle(Theme.ink)
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(Text("Room Makeover"))
    }
}

struct MakeoverRoomView: View {
    @Environment(AppModel.self) private var app
    let room: String
    @State private var spot: DecorSpot = .wallArt

    var body: some View {
        VStack(spacing: 0) {
            RoomPreview(room: room, placements: app.profile.decor.placements[room] ?? [:])
                .frame(maxHeight: 420)
            Picker(String(localized: "Spot"), selection: $spot) {
                Text("Wall art").tag(DecorSpot.wallArt)
                Text("Rug").tag(DecorSpot.rug)
                Text("Lamp").tag(DecorSpot.lamp)
                Text("Plant").tag(DecorSpot.plant)
                Text("Shelf").tag(DecorSpot.shelf)
            }
            .pickerStyle(.segmented)
            .padding()
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(DecorStyle.all) { style in
                        let usable = app.profile.canUse(style: style.id, entitlements: app.entitlements)
                        VStack(spacing: 6) {
                            Image("decor_\(spot.rawValue)_\(style.id)").resizable().scaledToFit().frame(width: 84, height: 84)
                            Text(LocalizedStringKey(style.id.capitalized)).font(.caption)
                            if usable {
                                Button(String(localized: "Place")) { app.place(style: style.id, spot: spot, in: room) }.buttonStyle(.borderedProminent)
                            } else if style.productID != nil {
                                Button(String(localized: "Shop")) { app.path.append(.shop) }.buttonStyle(.bordered)
                            } else {
                                Button { app.unlock(style: style.id) } label: {
                                    Label { Text("\(style.cost)") } icon: { Image("ui_coin").resizable().frame(width: 16, height: 16) }
                                }
                                .buttonStyle(.bordered)
                                    .accessibilityLabel(Text("Unlock for \(style.cost) coins"))
                            }
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.cream))
                    }
                }
                .padding(.horizontal)
            }
            Spacer()
        }
        .background(MenuBackground())
        .navigationTitle(Text(L10n.room(room)))
    }
}

/// The room with placed decor at fixed anchors (same anchors the game uses).
struct RoomPreview: View {
    let room: String
    let placements: [String: String]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                Image("room_\(room)").resizable().scaledToFill().frame(width: w, height: h).clipped()
                decor(.rug, x: 0.5, y: 0.78, size: 0.62)
                decor(.wallArt, x: 0.5, y: 0.17, size: 0.30)
                decor(.shelf, x: 0.80, y: 0.30, size: 0.28)
                decor(.lamp, x: 0.14, y: 0.58, size: 0.30)
                decor(.plant, x: 0.86, y: 0.62, size: 0.28)
            }
            .frame(width: w, height: h)
            .clipShape(RoundedRectangle(cornerRadius: 0))
        }
    }

    @ViewBuilder
    private func decor(_ spot: DecorSpot, x: CGFloat, y: CGFloat, size: CGFloat) -> some View {
        GeometryReader { geo in
            if let style = placements[spot.rawValue] {
                Image("decor_\(spot.rawValue)_\(style)").resizable().scaledToFit()
                    .frame(width: geo.size.width * size)
                    .position(x: geo.size.width * x, y: geo.size.height * y)
                    .transition(.scale.combined(with: .opacity))
            }
        }
    }
}

// MARK: - Shop

struct ShopView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        ZStack {
            MenuBackground()
            List {
                Section {
                    Text("Every level can be finished without spending money or watching ads. Purchases are optional extras.")
                        .font(.footnote).foregroundStyle(Theme.inkSoft)
                }
                Section(String(localized: "Forever")) {
                    row(ProductID.lifetime, String(localized: "Everything Bundle"), String(localized: "No forced ads, the Grand Tour collection and all three premium decor styles. One payment, forever."))
                    row(ProductID.removeAds, String(localized: "Remove Ads"), String(localized: "Permanently removes all between-level ads. Optional reward ads stay available if you want them."))
                    row(ProductID.grandTour, String(localized: "Grand Tour Collection"), String(localized: "120 hand-picked, extra-satisfying levels across every room."))
                }
                Section(String(localized: "Decor styles")) {
                    row(ProductID.decorMidcentury, String(localized: "Midcentury Decor"), String(localized: "Walnut, teal and sunset orange for every room."))
                    row(ProductID.decorJapandi, String(localized: "Japandi Decor"), String(localized: "Calm neutrals and clean lines for every room."))
                    row(ProductID.decorRoyal, String(localized: "Royal Decor"), String(localized: "Velvet purple and gold for every room."))
                }
                Section(String(localized: "Coins")) {
                    row(ProductID.coinsSmall, String(localized: "Coin Jar"), String(localized: "\(ProductID.coinGrant[ProductID.coinsSmall] ?? 0) coins for decor, hints and boosters."))
                    row(ProductID.coinsLarge, String(localized: "Coin Chest"), String(localized: "\(ProductID.coinGrant[ProductID.coinsLarge] ?? 0) coins for decor, hints and boosters."))
                    Button(String(localized: "Buy a hint (\(Economy.hintCost) coins)")) { if app.buyHint() { app.audio.play("coin") } }
                        .disabled(app.profile.coins < Economy.hintCost)
                }
                Section {
                    Button(String(localized: "Restore Purchases")) { Task { await app.restorePurchases() } }
                    if let error = app.store.loadError {
                        Text(error).font(.footnote).foregroundStyle(Theme.inkSoft)
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(Text("Shop"))
        .toolbar { ToolbarItem(placement: .topBarTrailing) { CounterPill(image: "ui_coin", value: app.profile.coins) } }
        .onAppear { app.analytics.log(.storeViewed) }
    }

    private func row(_ id: String, _ title: String, _ detail: String) -> some View {
        let owned = app.entitlements.owns(id)
        let product = app.store.product(id)
        return HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Theme.body(.headline))
                Text(detail).font(.footnote).foregroundStyle(Theme.inkSoft)
            }
            Spacer()
            if owned {
                Label(String(localized: "Owned"), systemImage: "checkmark.seal.fill").foregroundStyle(Theme.leaf).font(.footnote)
            } else if let product {
                Button(product.displayPrice) { Task { await app.purchase(id) } }
                    .buttonStyle(.borderedProminent)
                    .disabled(app.store.purchaseInFlight != nil)
            } else {
                ProgressView()
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Settings

struct SettingsView: View {
    @Environment(AppModel.self) private var app
    @State private var confirmReset = false

    var body: some View {
        let s = app.save.settings
        List {
            Section(String(localized: "Sound & feel")) {
                Toggle(String(localized: "Silent mode"), isOn: bind(\.silentMode))
                VStack(alignment: .leading) {
                    Text("Music")
                    Slider(value: bind(\.musicVolume), in: 0...1).accessibilityLabel(Text("Music volume"))
                }
                VStack(alignment: .leading) {
                    Text("Sound effects")
                    Slider(value: bind(\.effectsVolume), in: 0...1).accessibilityLabel(Text("Effects volume"))
                }
                Toggle(String(localized: "Room ambience"), isOn: bind(\.ambienceOn))
                Picker(String(localized: "Haptics"), selection: bind(\.hapticsLevel)) {
                    Text("Off").tag(0); Text("Light").tag(1); Text("Full").tag(2)
                }
            }
            Section(String(localized: "Play")) {
                Toggle(String(localized: "Mistake Shield"), isOn: bind(\.mistakeShield))
                Text("When on, a tap that would overflow the tray is stopped instead of ending the level.").font(.footnote).foregroundStyle(Theme.inkSoft)
                Toggle(String(localized: "Show daily streaks"), isOn: bind(\.showStreaks))
            }
            Section(String(localized: "Accessibility")) {
                Toggle(String(localized: "Reduce motion"), isOn: Binding(
                    get: { s.reducedMotion ?? UIAccessibility.isReduceMotionEnabled },
                    set: { v in app.updateSettings { $0.reducedMotion = v } }))
                Toggle(String(localized: "Shape marks on baskets"), isOn: bind(\.patternsForColor))
                Toggle(String(localized: "Show basket names"), isOn: bind(\.showNames))
                Button(String(localized: "Language")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
            }
            Section(String(localized: "Privacy")) {
                Toggle(String(localized: "Share anonymous gameplay stats"), isOn: bind(\.analyticsEnabled))
                Text("Stats stay on this device. They never include your name, contacts or location.").font(.footnote).foregroundStyle(Theme.inkSoft)
                if app.ads.privacyOptionsRequired {
                    Button(String(localized: "Ad privacy choices")) { app.ads.presentPrivacyOptions() }
                }
                Link(String(localized: "Privacy Policy"), destination: URL(string: "https://tuckaway.app/privacy")!)
                Link(String(localized: "Support"), destination: URL(string: "https://tuckaway.app/support")!)
            }
            Section {
                Button(String(localized: "Restore Purchases")) { Task { await app.restorePurchases() } }
                Button(String(localized: "Reset progress"), role: .destructive) { confirmReset = true }
            } footer: {
                Text("Tuckaway \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")")
            }
        }
        .navigationTitle(Text("Settings"))
        .confirmationDialog(String(localized: "Erase all progress? Purchases are kept and can be restored."), isPresented: $confirmReset, titleVisibility: .visible) {
            Button(String(localized: "Erase progress"), role: .destructive) {
                let entitlements = app.save.cachedEntitlements
                app.save = SaveFile()
                app.save.cachedEntitlements = entitlements
                app.persist()
            }
        }
    }

    private func bind<T>(_ key: WritableKeyPath<Settings, T>) -> Binding<T> {
        Binding(get: { app.save.settings[keyPath: key] }, set: { v in app.updateSettings { $0[keyPath: key] = v } })
    }
}

// MARK: - Stats & achievements

struct StatsView: View {
    @Environment(AppModel.self) private var app
    var body: some View {
        let st = app.profile.stats
        List {
            Section(String(localized: "Progress")) {
                row(String(localized: "Rooms tidied"), st.levelsWon)
                row(String(localized: "Items tucked away"), st.itemsTucked)
                row(String(localized: "Perfect (3-star) rooms"), st.perfectLevels)
                row(String(localized: "Daily Challenges solved"), st.dailiesWon)
                row(String(localized: "Best Endless run"), st.endlessBest)
                row(String(localized: "Shelves arranged"), st.placementsSolved)
                row(String(localized: "Rooms decorated"), st.roomsDecorated)
                row(String(localized: "Objects discovered"), app.profile.discovered.count)
                row(String(localized: "Longest streak (days)"), app.profile.playStreak.best)
            }
            Section(String(localized: "Your habits")) {
                row(String(localized: "Average session (min)"), app.analytics.local.averageSessionSeconds / 60)
                row(String(localized: "Hints used"), st.hintsUsed)
                row(String(localized: "Undos"), st.undos)
            }
        }
        .navigationTitle(Text("Your stats"))
    }
    private func row(_ title: String, _ value: Int) -> some View {
        HStack { Text(title); Spacer(); Text(value, format: .number).monospacedDigit().foregroundStyle(Theme.inkSoft) }
    }
}

struct AchievementsView: View {
    @Environment(AppModel.self) private var app
    var body: some View {
        List(Achievements.all) { a in
            let done = app.profile.achievements[a.id] != nil
            HStack {
                Image(systemName: done ? "rosette" : "lock").foregroundStyle(done ? Theme.gold : Theme.inkSoft)
                Text(LocalizedStringKey("ach.\(a.id)"))
                Spacer()
                Text("\(a.points)").monospacedDigit().foregroundStyle(Theme.inkSoft)
            }
            .accessibilityElement(children: .combine)
            .accessibilityValue(Text(done ? String(localized: "Unlocked") : String(localized: "Locked")))
        }
        .navigationTitle(Text("Achievements"))
    }
}
