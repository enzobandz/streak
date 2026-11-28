import SwiftUI
import TuckawayCore

struct HomeView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        let next = app.nextClassic()
        let nextIndex: Int = { if case .pack(_, let i) = next { return i }; return 0 }()
        let room = app.library.levels(.classic).indices.contains(nextIndex) ? app.library.levels(.classic)[nextIndex].environment : "cozy_bedroom"
        ZStack {
            MenuBackground()
            ScrollView {
                VStack(spacing: 18) {
                    header
                    Card(padding: 0) {
                        VStack(spacing: 0) {
                            Image("room_\(room)").resizable().scaledToFill().frame(height: 220).clipped()
                                .overlay(alignment: .bottomLeading) {
                                    Text(L10n.room(room)).font(Theme.body(.headline)).padding(10)
                                        .background(Capsule().fill(Theme.cream.opacity(0.9))).padding(12)
                                }
                                .accessibilityHidden(true)
                            VStack(spacing: 10) {
                                Text("Level \(nextIndex + 1)").font(Theme.title(.title2)).foregroundStyle(Theme.ink)
                                if let tier = app.library.levels(.classic).indices.contains(nextIndex) ? app.library.levels(.classic)[nextIndex].metrics?.tier : nil {
                                    Text(LocalizedStringKey(tier.key.capitalized)).font(Theme.body(.caption)).padding(.horizontal, 10).padding(.vertical, 3)
                                        .background(Capsule().fill(Theme.color(for: tier).opacity(0.2))).foregroundStyle(Theme.ink)
                                }
                                Button(String(localized: "Play")) { Task { await app.start(next) } }
                                    .buttonStyle(ChunkyButtonStyle())
                                    .accessibilityIdentifier("play")
                                if let run = app.save.run, run.ref != next {
                                    Button(String(localized: "Resume \(app.title(for: run.ref))")) { Task { await app.start(run.ref) } }
                                        .buttonStyle(.bordered)
                                }
                            }
                            .padding(16)
                        }
                    }
                    dailyCard
                    grid
                }
                .padding(16)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tuckaway").font(Theme.title(.largeTitle)).foregroundStyle(Theme.ink)
                let lvl = PlayerProfile.level(forXP: app.profile.xp)
                ProgressView(value: Double(lvl.into), total: Double(lvl.needed)) {
                    Text("Player level \(lvl.level)").font(Theme.body(.caption)).foregroundStyle(Theme.inkSoft)
                }
                .tint(Theme.sky)
                .frame(maxWidth: 180)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                CounterPill(image: "ui_coin", value: app.profile.coins)
                if app.save.settings.showStreaks && app.profile.playStreak.current > 1 {
                    Label("\(app.profile.playStreak.current)", systemImage: "flame.fill").font(Theme.body(.caption)).foregroundStyle(Theme.accent)
                        .accessibilityLabel(Text("\(app.profile.playStreak.current) day streak"))
                }
            }
        }
    }

    private var dailyCard: some View {
        let done = app.profile.dailyResults[app.today] != nil
        return Card {
            HStack {
                Image(systemName: "calendar").font(.title).foregroundStyle(Theme.accent)
                VStack(alignment: .leading) {
                    Text("Daily Challenge").font(Theme.body(.headline))
                    Text(done ? String(localized: "Solved today. Come back tomorrow!") : String(localized: "A fresh puzzle, the same for everyone."))
                        .font(Theme.body(.caption)).foregroundStyle(Theme.inkSoft)
                }
                Spacer()
                Button(done ? String(localized: "Replay") : String(localized: "Play")) { Task { await app.start(app.dailyRef()) } }
                    .buttonStyle(.borderedProminent)
                    .disabled(!app.profile.isUnlocked(.daily))
            }
        }
        .opacity(app.profile.isUnlocked(.daily) ? 1 : 0.6)
    }

    private var grid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            tile(String(localized: "All modes"), "square.grid.2x2.fill") { app.path.append(.modes) }
            tile(String(localized: "Missions"), "checklist") { app.path.append(.missions) }
            tile(String(localized: "Makeover"), "paintbrush.fill") { app.path.append(.makeover) }
            tile(String(localized: "Collection"), "books.vertical.fill") { app.path.append(.collection) }
            tile(String(localized: "Shop"), "bag.fill") { app.path.append(.shop) }
            tile(String(localized: "Settings"), "gearshape.fill") { app.path.append(.settings) }
        }
    }

    private func tile(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol).font(.title2)
                Text(title).font(Theme.body(.subheadline)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 78)
            .background(RoundedRectangle(cornerRadius: 18).fill(Theme.cream))
            .foregroundStyle(Theme.ink)
        }
    }
}

struct ModesView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        ZStack {
            MenuBackground()
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(GameMode.allCases) { mode in
                        let unlocked = app.profile.isUnlocked(mode)
                        Button { open(mode) } label: {
                            HStack(spacing: 14) {
                                Image(systemName: L10n.modeSymbol(mode)).font(.title2).frame(width: 40)
                                    .foregroundStyle(unlocked ? Theme.accent : Theme.inkSoft)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L10n.mode(mode)).font(Theme.body(.headline)).foregroundStyle(Theme.ink)
                                    Text(unlocked ? L10n.modeBlurb(mode) : String(localized: "Unlocks at level \(mode.unlockAtClassicLevel)"))
                                        .font(Theme.body(.caption)).foregroundStyle(Theme.inkSoft).multilineTextAlignment(.leading)
                                }
                                Spacer()
                                Image(systemName: unlocked ? "chevron.right" : "lock.fill").foregroundStyle(Theme.inkSoft)
                            }
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 18).fill(Theme.cream))
                        }
                        .disabled(!unlocked)
                        .accessibilityHint(Text(unlocked ? L10n.modeBlurb(mode) : ""))
                    }
                    if app.entitlements.hasPack(.grandTour) {
                        Button { app.path.append(.levels(.grandTour)) } label: {
                            Label(String(localized: "Grand Tour collection"), systemImage: "star.circle.fill").frame(maxWidth: .infinity).padding()
                                .background(RoundedRectangle(cornerRadius: 18).fill(Theme.cream))
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(Text("Modes"))
    }

    private func open(_ mode: GameMode) {
        switch mode {
        case .classic: app.path.append(.levels(.classic))
        case .deepClean: app.path.append(.levels(.deepClean))
        case .closet: app.path.append(.levels(.closet))
        case .expert: app.path.append(.levels(.expert))
        case .zen: Task { await app.start(app.newZen()) }
        case .daily: Task { await app.start(app.dailyRef()) }
        case .endless: Task { await app.start(app.endlessRef()) }
        case .speed: Task { await app.start(app.newSpeed()) }
        case .perfectPlacement: app.path.append(.placement)
        case .makeover: app.path.append(.makeover)
        }
    }
}

struct LevelMapView: View {
    @Environment(AppModel.self) private var app
    let pack: PackID

    var body: some View {
        let levels = app.library.levels(pack)
        let cleared = app.profile.cleared(pack)
        ZStack {
            MenuBackground()
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                        ForEach(levels.indices, id: \.self) { i in
                            let unlocked = i <= cleared
                            let stars = app.profile.stars["\(pack.rawValue):\(i)"] ?? 0
                            Button { Task { await app.start(.pack(pack, index: i)) } } label: {
                                VStack(spacing: 2) {
                                    Text("\(i + 1)").font(Theme.body(.headline)).monospacedDigit()
                                    HStack(spacing: 1) {
                                        ForEach(0..<3, id: \.self) { s in
                                            Image(systemName: s < stars ? "star.fill" : "star").font(.system(size: 8))
                                        }
                                    }
                                    .foregroundStyle(Theme.gold)
                                }
                                .frame(maxWidth: .infinity, minHeight: 56)
                                .background(RoundedRectangle(cornerRadius: 14).fill(i == cleared ? Theme.accent.opacity(0.25) : Theme.cream))
                                .foregroundStyle(unlocked ? Theme.ink : Theme.inkSoft.opacity(0.4))
                            }
                            .disabled(!unlocked || !app.entitlements.hasPack(pack))
                            .id(i)
                            .accessibilityLabel(Text("Level \(i + 1), \(stars) stars"))
                        }
                    }
                    .padding(16)
                }
                .onAppear { proxy.scrollTo(max(0, cleared - 5), anchor: .top) }
            }
        }
        .navigationTitle(Text(L10n.mode(pack == .classic ? .classic : (pack == .deepClean ? .deepClean : (pack == .closet ? .closet : (pack == .expert ? .expert : .classic))))))
    }
}

struct MissionsView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        ZStack {
            MenuBackground()
            List {
                Section(String(localized: "Today")) {
                    ForEach(app.profile.missions.missions) { m in
                        HStack {
                            Image(systemName: m.done ? "checkmark.circle.fill" : "circle").foregroundStyle(m.done ? Theme.leaf : Theme.inkSoft)
                            Text(describe(m.goal))
                            Spacer()
                            Text("\(m.progress)/\(m.target)").monospacedDigit().foregroundStyle(Theme.inkSoft)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    Text("Each mission gives \(Economy.missionReward) coins. Missions refresh daily, and nothing is lost if you skip a day.")
                        .font(.footnote).foregroundStyle(Theme.inkSoft)
                }
                Section(String(localized: "This week")) {
                    let w = app.profile.weekly
                    Text("Win \(WeeklyChallenge.targetWins) levels and earn \(WeeklyChallenge.targetStars) stars")
                    ProgressView(value: Double(min(w.wins, WeeklyChallenge.targetWins)), total: Double(WeeklyChallenge.targetWins)) { Text("Wins \(w.wins)") }
                    ProgressView(value: Double(min(w.stars, WeeklyChallenge.targetStars)), total: Double(WeeklyChallenge.targetStars)) { Text("Stars \(w.stars)") }
                }
                Section {
                    NavigationLink(value: Route.achievements) { Label(String(localized: "Achievements"), systemImage: "rosette") }
                    NavigationLink(value: Route.stats) { Label(String(localized: "Your stats"), systemImage: "chart.bar.fill") }
                    if app.gameCenter.isAuthenticated {
                        Button { app.gameCenter.showDashboard() } label: { Label(String(localized: "Game Center"), systemImage: "gamecontroller.fill") }
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(Text("Missions"))
        .onAppear { app.save.profile.missions.ensure(day: app.today) }
    }

    private func describe(_ g: Mission.Goal) -> String {
        switch g {
        case .winLevels(let n): return String(localized: "Tidy \(n) rooms")
        case .tuckMaterial(let m, let n): return String(localized: "Tuck away \(n) \(L10n.material(m)) items")
        case .tuckCategory(let c, let n): return String(localized: "Tuck away \(n) items: \(L10n.category(c))")
        case .perfectLevels(let n): return String(localized: "Earn 3 stars \(n) times")
        case .playMode(let m): return String(localized: "Play \(L10n.mode(m))")
        case .winWithoutTray: return String(localized: "Finish a room without using the tray")
        case .winDaily: return String(localized: "Solve the Daily Challenge")
        }
    }
}
