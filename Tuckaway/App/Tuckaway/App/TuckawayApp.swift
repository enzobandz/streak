import SwiftUI
import TuckawayCore

@main
struct TuckawayApp: App {
    @State private var app = AppModel()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                .task { app.launch() }
                .onChange(of: phase) { _, p in
                    switch p {
                    case .background: app.enterBackground()
                    case .active: app.enterForeground()
                    default: break
                    }
                }
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        @Bindable var app = app
        NavigationStack(path: $app.path) {
            HomeView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .modes: ModesView()
                    case .levels(let pack): LevelMapView(pack: pack)
                    case .collection: CollectionView()
                    case .makeover: MakeoverView()
                    case .makeoverRoom(let room): MakeoverRoomView(room: room)
                    case .shop: ShopView()
                    case .settings: SettingsView()
                    case .stats: StatsView()
                    case .achievements: AchievementsView()
                    case .placement: PlacementListView()
                    case .placementPuzzle(let n): PlacementPuzzleView(number: n)
                    case .missions: MissionsView()
                    }
                }
        }
        .tint(Theme.accentDeep)
        .fullScreenCover(item: $app.game) { ctx in
            GameView(context: ctx).environment(app)
        }
        .overlay(alignment: .top) {
            if let toast = app.toast {
                Text(toast)
                    .font(Theme.body(.subheadline))
                    .padding(14)
                    .background(Capsule().fill(Theme.cream).shadow(radius: 6))
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .task {
                        try? await Task.sleep(for: .seconds(2.5))
                        app.toast = nil
                    }
            }
        }
        .overlay {
            if app.loadingLevel {
                ProgressView(String(localized: "Preparing the room…"))
                    .padding(20)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Theme.cream))
            }
        }
        .animation(.spring, value: app.toast)
    }
}
