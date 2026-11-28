import GameKit
import Network
import TuckawayCore

/// Optional Game Center: achievements and Daily/Endless/Speed leaderboards.
/// Never required; the game is fully playable signed out or offline.
@MainActor
@Observable
final class GameCenterService {
    private(set) var isAuthenticated = false

    enum Board {
        /// Fewest moves in today's Daily (lower is better; configure as "low to high").
        static func daily(day: Int) -> String { "tuckaway.lb.daily" }
        static let endless = "tuckaway.lb.endless"
        static let speed = "tuckaway.lb.speed"
    }

    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] controller, _ in
            Task { @MainActor in
                if let controller, let root = AdService.rootViewController() {
                    root.present(controller, animated: true)
                }
                self?.isAuthenticated = GKLocalPlayer.local.isAuthenticated
            }
        }
    }

    func submit(score: Int, to board: String) {
        guard isAuthenticated else { return }
        GKLeaderboard.submitScore(score, context: 0, player: GKLocalPlayer.local, leaderboardIDs: [board]) { _ in }
    }

    func report(achievements ids: [String]) {
        guard isAuthenticated, !ids.isEmpty else { return }
        let list = ids.compactMap { id -> GKAchievement? in
            guard let info = Achievements.all.first(where: { $0.id == id }) else { return nil }
            let a = GKAchievement(identifier: info.gameCenterID)
            a.percentComplete = 100
            a.showsCompletionBanner = true
            return a
        }
        GKAchievement.report(list) { _ in }
    }

    func showDashboard() {
        guard isAuthenticated else { return }
        GKAccessPoint.shared.trigger(state: .dashboard) {}
    }
}

/// Network reachability, used only to decide whether ads / Game Center are attempted.
@MainActor
@Observable
final class Connectivity {
    private(set) var online = true
    private let monitor = NWPathMonitor()

    func start() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in self?.online = path.status == .satisfied }
        }
        monitor.start(queue: DispatchQueue(label: "tuckaway.connectivity"))
    }
}
