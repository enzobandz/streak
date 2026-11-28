import SwiftUI
import TuckawayCore

/// A level being played, plus everything the UI needs to present it.
@MainActor
final class GameContext: Identifiable {
    let id = UUID()
    let session: GameSession
    let title: String
    let environment: String
    let tutorial: Mechanic?
    var startedAt = Date()
    var beforeSnapshot: UIImage?

    init(session: GameSession, title: String, tutorial: Mechanic?) {
        self.session = session
        self.title = title
        self.environment = session.level.environment
        self.tutorial = tutorial
    }
}

enum Route: Hashable {
    case modes, levels(PackID), collection, makeover, makeoverRoom(String), shop, settings, stats, achievements
    case placement, placementPuzzle(Int), missions
}

/// App-wide state and coordination. Owns persistence and services; views stay thin.
@MainActor
@Observable
final class AppModel {
    private let storeFile: SaveStore
    var save: SaveFile
    let library: LevelLibrary
    let audio = AudioService()
    let haptics = HapticsService()
    let ads = AdService()
    let gameCenter = GameCenterService()
    let connectivity = Connectivity()
    let analytics: Analytics
    let store: StoreService

    var path: [Route] = []
    var game: GameContext?
    var loadingLevel = false
    var lastReward: RewardSummary?
    var toast: String?

    private var sessionStart = Date()
    private var levelsSinceAd = 0
    private var lastAdAt = Date.distantPast
    private var adsThisSession = 0

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Tuckaway")
        storeFile = SaveStore(directory: dir)
        let (loaded, _) = storeFile.load()
        save = loaded
        library = LevelLibrary.bundled ?? LevelLibrary(packs: [:])
        analytics = Analytics(local: loaded.analytics, enabled: loaded.settings.analyticsEnabled)
        store = StoreService(cached: loaded.cachedEntitlements)
    }

    // MARK: - Lifecycle

    var today: Int { ProceduralLevels.dayNumber(for: Date()) }
    var profile: PlayerProfile { save.profile }
    var entitlements: EntitlementSet { store.entitlements }

    func launch() {
        applySettings()
        audio.start()
        haptics.start()
        connectivity.start()
        save.profile.refillFreeHints(day: today)
        save.profile.missions.ensure(day: today)
        if save.lastAdDay != today { save.lastAdDay = today; save.adsShownToday = 0; save.rewardedToday = 0 }
        store.grantConsumable = { [weak self] product, txn in self?.grant(product: product, transaction: txn) ?? false }
        store.onEntitlementsChanged = { [weak self] e in
            self?.save.cachedEntitlements = e
            self?.persist()
        }
        store.start()
        gameCenter.authenticate()
        analytics.log(.sessionStart(day: today))
        sessionStart = Date()
        audio.playMusic(AudioService.musicForNow())
        // Ads/consent are deferred until the player has finished a few levels (see AdPolicy).
        if save.profile.classicCleared >= AdPolicy().firstEligibleClassicLevel - 3 { ads.start(online: connectivity.online) }
    }

    func enterBackground() {
        if let game, !game.session.isFinished { save.run = game.session.savedRun() }
        analytics.log(.sessionEnd(seconds: Int(Date().timeIntervalSince(sessionStart))))
        persist()
    }

    func enterForeground() {
        sessionStart = Date()
        analytics.log(.sessionStart(day: today))
        save.profile.refillFreeHints(day: today)
        audio.restartIfNeeded()
    }

    func persist() {
        save.analytics = analytics.local
        try? storeFile.save(save)
    }

    func applySettings() {
        let s = save.settings
        audio.effectsVolume = Float(s.effectsVolume)
        audio.musicVolume = Float(s.musicVolume)
        audio.silent = s.silentMode
        audio.ambienceOn = s.ambienceOn
        haptics.level = s.hapticsLevel
        analytics.enabled = s.analyticsEnabled
    }

    func updateSettings(_ change: (inout Settings) -> Void) {
        change(&save.settings)
        applySettings()
        persist()
    }

    var reduceMotion: Bool { save.settings.reducedMotion ?? UIAccessibility.isReduceMotionEnabled }

    // MARK: - Starting levels

    func title(for ref: LevelRef) -> String {
        switch ref {
        case .pack(let p, let i):
            switch p {
            case .classic: return String(localized: "Level \(i + 1)")
            case .deepClean: return String(localized: "Deep Clean \(i + 1)")
            case .closet: return String(localized: "Closet \(i + 1)")
            case .expert: return String(localized: "Expert \(i + 1)")
            case .grandTour: return String(localized: "Grand Tour \(i + 1)")
            }
        case .daily: return String(localized: "Daily Challenge")
        case .endless(_, let i): return String(localized: "Endless \(i + 1)")
        case .zen: return String(localized: "Zen")
        case .speed: return String(localized: "Speed Tidy")
        }
    }

    /// Returns the level for a reference: shipped packs are instant; procedural levels are
    /// generated and solver-verified off the main thread.
    func level(for ref: LevelRef) async -> Level? {
        switch ref {
        case .pack(let p, let i):
            let levels = library.levels(p)
            return i < levels.count ? levels[i] : nil
        case .daily(let day):
            return await Task.detached(priority: .userInitiated) { ProceduralLevels.make(ProceduralLevels.dailyPlan(day: day)) }.value
        case .endless(let run, let i):
            return await Task.detached(priority: .userInitiated) { ProceduralLevels.make(ProceduralLevels.endlessPlan(run: run, index: i)) }.value
        case .zen(let seed):
            return await Task.detached(priority: .userInitiated) { ProceduralLevels.make(ProceduralLevels.zenPlan(seed: seed)) }.value
        case .speed(let seed):
            return await Task.detached(priority: .userInitiated) { ProceduralLevels.make(ProceduralLevels.speedPlan(seed: seed)) }.value
        }
    }

    func canPlay(_ ref: LevelRef) -> Bool {
        switch ref {
        case .pack(let p, let i):
            guard entitlements.hasPack(p) else { return false }
            return i <= save.profile.cleared(p)
        default: return save.profile.isUnlocked(ref.mode)
        }
    }

    func start(_ ref: LevelRef) async {
        guard !loadingLevel, canPlay(ref) else { return }
        loadingLevel = true
        defer { loadingLevel = false }
        guard let level = await level(for: ref) else {
            toast = String(localized: "That puzzle couldn't be prepared. Please try again.")
            return
        }
        let shield = save.settings.mistakeShield
        let session: GameSession
        if let run = save.run, run.ref == ref, let restored = GameSession.restore(run, level: level, shield: shield) {
            session = restored
        } else {
            guard let fresh = try? GameSession(ref: ref, level: level, shield: shield) else { return }
            session = fresh
        }
        save.run = nil
        let tutorial = level.introduces.flatMap { save.tutorialsSeen.contains($0.rawValue) ? nil : $0 }
        game = GameContext(session: session, title: title(for: ref), tutorial: tutorial)
        analytics.log(.levelStart(ref: ref.key, mode: ref.mode))
        audio.playAmbience(AudioService.ambience(for: level.environment))
    }

    func nextClassic() -> LevelRef { .pack(.classic, index: min(save.profile.classicCleared, PackID.classic.levelCount - 1)) }
    func dailyRef() -> LevelRef { .daily(day: today) }
    func newZen() -> LevelRef { .zen(seed: UInt64.random(in: 1...UInt64.max)) }
    func newSpeed() -> LevelRef { .speed(seed: UInt64(today) &* 7919 &+ UInt64(save.profile.stats.speedWon)) }

    func endlessRef(continuing: Bool = true) -> LevelRef {
        if !continuing || save.endlessRun == nil {
            save.endlessRun = UInt64.random(in: 1...UInt64.max)
            save.endlessIndex = 0
        }
        return .endless(run: save.endlessRun!, index: save.endlessIndex)
    }

    func markTutorialSeen(_ m: Mechanic) {
        save.tutorialsSeen.insert(m.rawValue)
        persist()
    }

    // MARK: - Finishing

    /// Records the result, grants rewards and reports achievements. Returns the summary.
    @discardableResult
    func finish(_ context: GameContext) -> RewardSummary {
        let result = context.session.result()
        let summary = save.profile.record(result, day: today)
        analytics.log(.levelEnd(ref: result.ref.key, mode: result.ref.mode, won: result.won, reason: result.lossReason,
                                seconds: result.seconds, moves: result.moves, hints: result.hintsUsed, undos: result.undosUsed))
        if result.won {
            levelsSinceAd += 1
            switch result.ref {
            case .daily: gameCenter.submit(score: result.moves, to: GameCenterService.Board.daily(day: today))
            case .endless(_, let i):
                save.endlessIndex = i + 1
                gameCenter.submit(score: i + 1, to: GameCenterService.Board.endless)
            case .speed:
                if let left = context.session.secondsRemaining { gameCenter.submit(score: left * 10 + result.moves, to: GameCenterService.Board.speed) }
            default: break
            }
        } else if case .endless = result.ref {
            save.endlessRun = nil // an Endless run ends on a loss; best is kept in stats
        }
        gameCenter.report(achievements: summary.newAchievements)
        if save.profile.classicCleared >= AdPolicy().firstEligibleClassicLevel - 3 { ads.start(online: connectivity.online) }
        save.run = nil
        lastReward = summary
        persist()
        return summary
    }

    /// Leaving a level unfinished keeps it resumable.
    func leave(_ context: GameContext) {
        if !context.session.isFinished {
            save.run = context.session.savedRun()
            analytics.log(.levelAbandon(ref: context.session.ref.key, mode: context.session.mode,
                                        seconds: context.session.elapsed, moves: context.session.moves.count))
        }
        game = nil
        persist()
        audio.playAmbience(nil)
    }

    /// Between levels only, after a win, subject to AdPolicy (never during play).
    func maybeShowInterstitial(after context: GameContext) {
        if save.lastAdDay != today { save.lastAdDay = today; save.adsShownToday = 0; save.rewardedToday = 0 }
        let decision = ads.policy.interstitial(.init(
            entitlements: entitlements, online: connectivity.online, consentAllowsAds: ads.canRequestAds,
            mode: context.session.mode, wonLastLevel: context.session.outcome == .won, inPuzzle: false,
            classicCleared: save.profile.classicCleared, levelsSinceLastAd: levelsSinceAd,
            secondsSinceLastAd: Date().timeIntervalSince(lastAdAt), shownThisSession: adsThisSession,
            shownToday: save.adsShownToday))
        if ads.showInterstitial(decision) {
            levelsSinceAd = 0
            lastAdAt = Date()
            adsThisSession += 1
            save.adsShownToday += 1
            analytics.log(.adShown(kind: "interstitial"))
        }
    }

    var rewardedAvailable: Bool {
        ads.rewardedReady && ads.policy.rewardedAvailable(online: connectivity.online, consentAllowsAds: ads.canRequestAds,
                                                          shownToday: save.rewardedToday)
    }

    /// Optional rewarded ad; the reward is granted only if the ad completes.
    func watchRewarded(_ offer: RewardedOffer, grant: @escaping @MainActor () -> Void) {
        guard rewardedAvailable else { return }
        _ = ads.showRewarded { [weak self] in
            self?.save.rewardedToday += 1
            self?.analytics.log(.adRewarded(offer: offer))
            grant()
            self?.persist()
        }
    }

    // MARK: - Economy actions

    func useHint(_ context: GameContext) async -> HintResult {
        guard save.profile.hints > 0 else { return .unavailable }
        let r = await context.session.requestHint()
        if case .move = r {
            save.profile.hints -= 1
            analytics.log(.hintUsed(ref: context.session.ref.key))
        }
        persist()
        return r
    }

    func useBooster(_ b: BoosterKind, in context: GameContext) -> Bool {
        guard (save.profile.boosters[b] ?? 0) > 0, context.session.useBooster(b) else { return false }
        save.profile.boosters[b, default: 0] -= 1
        analytics.log(.boosterUsed(ref: context.session.ref.key, booster: b))
        persist()
        return true
    }

    func buy(_ b: BoosterKind) -> Bool {
        let ok = save.profile.buyBooster(b)
        if ok { persist() }
        return ok
    }

    func buyHint() -> Bool {
        let ok = save.profile.buyHint()
        if ok { persist() }
        return ok
    }

    private func grant(product: String, transaction: UInt64) -> Bool {
        guard !save.processedTransactions.contains(transaction), let coins = ProductID.coinGrant[product] else { return false }
        save.processedTransactions.insert(transaction)
        save.profile.coins += coins
        analytics.log(.purchase(product: product))
        persist()
        toast = String(localized: "\(coins) coins added. Thank you!")
        return true
    }

    func purchase(_ product: String) async {
        analytics.log(.storeViewed)
        switch await store.purchase(product) {
        case .purchased:
            if ProductID.nonConsumables.contains(product) { analytics.log(.purchase(product: product)) }
            toast = String(localized: "Thank you! Your purchase is ready.")
        case .pending: toast = String(localized: "Your purchase is waiting for approval.")
        case .cancelled: break
        case .failed(let message): toast = message
        }
        persist()
    }

    func restorePurchases() async {
        let ok = await store.restore()
        analytics.log(.restore(success: ok))
        toast = ok ? String(localized: "Purchases restored.") : String(localized: "Couldn't reach the App Store. Please try again.")
        persist()
    }

    // MARK: - Makeover & placement

    func place(style: String, spot: DecorSpot, in room: String) {
        do {
            let unlocked = try save.profile.place(style: style, spot: spot, in: room, entitlements: entitlements)
            gameCenter.report(achievements: unlocked)
            audio.play("sparkle")
            haptics.place()
            persist()
        } catch MakeoverError.styleLocked {
            toast = String(localized: "Unlock this style first.")
        } catch {
            toast = String(localized: "Finish this room's levels to decorate it.")
        }
    }

    func unlock(style: String) {
        do {
            try save.profile.unlockStyle(style)
            audio.play("coin")
            persist()
        } catch MakeoverError.outOfSeason {
            toast = String(localized: "This seasonal style returns in its season.")
        } catch {
            toast = String(localized: "Not enough coins yet.")
        }
    }

    func placementSolved(_ n: Int, swaps: Int) {
        let key = "placement:\(n)"
        let first = save.profile.stars[key] == nil
        save.profile.stars[key] = 3
        if first {
            save.profile.stats.placementsSolved += 1
            save.profile.coins += 15
            let done = save.profile.missions.recordPlacement(day: today)
            save.profile.coins += done.count * Economy.missionReward
            gameCenter.report(achievements: Achievements.evaluate(&save.profile))
        }
        save.placementProgress[String(n)] = nil
        persist()
    }
}
