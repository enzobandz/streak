import SwiftUI
import SpriteKit
import TuckawayCore

/// Bridges the SpriteKit scene to SwiftUI state.
@MainActor
@Observable
final class GameHUDModel: GameSceneHost {
    var finished: Outcome?
    var message: String?
    var before: UIImage?
    var after: UIImage?
    var hint: HintResult?
    var paused = false
    private var messageTask: Task<Void, Never>?

    func sceneDidFinish(_ outcome: Outcome) { finished = outcome }

    func sceneMessage(_ text: String) {
        message = text
        messageTask?.cancel()
        messageTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            if !Task.isCancelled { self?.message = nil }
        }
    }

    func sceneSnapshotReady(before: UIImage) { if self.before == nil { self.before = before } }
}

struct GameView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    let context: GameContext
    @State private var hud = GameHUDModel()
    @State private var scene: GameScene?
    @State private var showTutorial = false
    @State private var reward: RewardSummary?
    @State private var showBoosterShop: BoosterKind?
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var session: GameSession { context.session }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let scene {
                    SpriteView(scene: scene, preferredFramesPerSecond: 120, options: [.ignoresSiblingOrder])
                        .ignoresSafeArea()
                        .accessibilityHidden(voiceOver)
                } else {
                    MenuBackground()
                }
                VStack(spacing: 0) {
                    topBar
                    Spacer()
                    boosterBar
                }
                .padding(.horizontal, 12)
                if let message = hud.message {
                    Text(message)
                        .font(Theme.body(.subheadline))
                        .multilineTextAlignment(.center)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.cream).shadow(radius: 6))
                        .padding(.horizontal, 30)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .accessibilityAddTraits(.updatesFrequently)
                }
                if voiceOver && hud.finished == nil {
                    AccessibleControls(context: context, scene: scene)
                }
                if showTutorial, let m = context.tutorial {
                    TutorialCard(mechanic: m) {
                        showTutorial = false
                        app.markTutorialSeen(m)
                    }
                }
                if let outcome = hud.finished {
                    Color.black.opacity(0.35).ignoresSafeArea()
                    if outcome == .won, let reward {
                        ResultsView(context: context, reward: reward, before: hud.before, after: hud.after)
                    } else if case .lost(let reason) = outcome {
                        LossView(context: context, reason: reason, onUndo: undoAfterLoss, onContinue: continueAfterLoss)
                    }
                }
                if hud.paused { PauseMenu(context: context, onResume: { hud.paused = false }, onRestart: restart) }
            }
            .onAppear { setUp(size: geo.size, insets: geo.safeAreaInsets) }
            .onChange(of: geo.safeAreaInsets) { _, insets in
                scene?.safeTop = insets.top
                scene?.safeBottom = insets.bottom
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: hud.message)
        .animation(.easeInOut(duration: 0.25), value: hud.finished)
        .onChange(of: hud.finished) { _, outcome in
            guard let outcome else { return }
            if outcome == .won { hud.after = scene?.snapshot() }
            reward = app.finish(context)
        }
        .onChange(of: phase) { _, p in
            if p != .active { hud.paused = session.outcome == .playing }
            scene?.isPaused = p != .active
        }
        .onReceive(ticker) { _ in
            guard phase == .active, !hud.paused, session.outcome == .playing, hud.finished == nil else { return }
            session.tick()
            if case .lost(.timeUp) = session.outcome {
                scene?.animate(session.lastEvents)
                hud.finished = session.outcome
            }
        }
        .sheet(item: $showBoosterShop) { b in BoosterShopSheet(booster: b) }
        .statusBarHidden(false)
    }

    private func setUp(size: CGSize, insets: EdgeInsets) {
        guard scene == nil else { return }
        let s = GameScene(context: context, app: app, size: size)
        s.safeTop = insets.top
        s.safeBottom = insets.bottom
        s.host = hud
        scene = s
        showTutorial = context.tutorial != nil
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack(spacing: 10) {
            Button { hud.paused = true } label: {
                Image(systemName: "pause.fill").font(.title3.weight(.bold))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Theme.cream.opacity(0.92)))
            }
            .accessibilityLabel(Text("Pause"))
            VStack(alignment: .leading, spacing: 4) {
                Text(context.title).font(Theme.body(.headline)).foregroundStyle(Theme.ink)
                ProgressView(value: session.tidyProgress)
                    .tint(Theme.leaf)
                    .accessibilityLabel(Text("Room tidied"))
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(Capsule().fill(Theme.cream.opacity(0.92)))
            if let left = session.secondsRemaining {
                Label("\(left)", systemImage: "stopwatch")
                    .font(Theme.body(.headline)).monospacedDigit()
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(Capsule().fill(left <= 10 ? Theme.accent.opacity(0.9) : Theme.cream.opacity(0.92)))
                    .foregroundStyle(left <= 10 ? .white : Theme.ink)
                    .accessibilityLabel(Text("\(left) seconds left"))
            }
        }
        .padding(.top, 4)
        .foregroundStyle(Theme.ink)
    }

    // MARK: Boosters

    private var boosterBar: some View {
        let rules = session.mode.rules
        return HStack(spacing: 10) {
            BoosterButton(symbol: "arrow.uturn.backward", title: String(localized: "Undo"),
                          badge: session.undoLimit.map { "\(max(0, $0 - session.undosUsed))" },
                          enabled: session.canUndo && session.outcome == .playing) {
                if session.undo() { app.audio.play("undo"); scene?.resync() }
            }
            if rules.hintsAllowed {
                BoosterButton(symbol: "lightbulb.fill", title: String(localized: "Hint"), badge: "\(app.profile.hints)",
                              enabled: session.outcome == .playing) { Task { await hint() } }
            }
            if rules.boostersAllowed {
                BoosterButton(symbol: "plus.square.on.square", title: String(localized: "+1 Slot"),
                              badge: "\(app.profile.boosters[.extraSlot] ?? 0)", enabled: session.outcome == .playing) {
                    useBooster(.extraSlot)
                }
                BoosterButton(symbol: "sparkle.magnifyingglass", title: String(localized: "Magnet"),
                              badge: "\(app.profile.boosters[.magnet] ?? 0)", enabled: session.outcome == .playing) {
                    useBooster(.magnet)
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.bottom, 2)
    }

    private func hint() async {
        guard app.profile.hints > 0 else {
            hud.sceneMessage(String(localized: "You're out of hints. Get more in the shop, from daily missions, or by watching an optional ad."))
            return
        }
        let r = await app.useHint(context)
        switch r {
        case .move(let m): scene?.showHint(m)
        case .undo(let n): hud.sceneMessage(String(localized: "This room can't be finished from here. Undo \(n) move(s) to get back on track."))
        case .unavailable: hud.sceneMessage(String(localized: "Take your time. There's no rush to find the next move."))
        }
    }

    private func useBooster(_ b: BoosterKind) {
        if (app.profile.boosters[b] ?? 0) == 0 { showBoosterShop = b; return }
        if app.useBooster(b, in: context) {
            app.audio.play(b == .magnet ? "magnet" : "extra_slot")
            if b == .magnet { scene?.animate(session.lastEvents) } else { scene?.resync() }
        }
    }

    private func undoAfterLoss() {
        if session.undo() {
            hud.finished = nil
            reward = nil
            scene?.resync()
        }
    }

    private func continueAfterLoss() {
        if session.continueWithExtraSlot() {
            hud.finished = nil
            reward = nil
            app.audio.play("extra_slot")
            scene?.resync()
        }
    }

    private func restart() {
        session.restart()
        hud.paused = false
        hud.finished = nil
        scene?.resync()
    }
}

struct BoosterButton: View {
    let symbol: String
    let title: String
    let badge: String?
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: symbol).font(.title2.weight(.semibold))
                Text(title).font(Theme.body(.caption2)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(RoundedRectangle(cornerRadius: 16).fill(Theme.cream.opacity(0.94)))
            .overlay(alignment: .topTrailing) {
                if let badge {
                    Text(badge).font(.caption2.weight(.heavy)).monospacedDigit()
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Capsule().fill(Theme.accent)).foregroundStyle(.white)
                        .offset(x: -4, y: 4)
                }
            }
            .foregroundStyle(enabled ? Theme.ink : Theme.inkSoft.opacity(0.5))
        }
        .disabled(!enabled)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(badge ?? ""))
    }
}

struct TutorialCard: View {
    let mechanic: Mechanic
    let done: () -> Void
    var body: some View {
        let info = L10n.mechanic(mechanic)
        ZStack {
            Color.black.opacity(0.3).ignoresSafeArea()
            Card {
                VStack(spacing: 14) {
                    Image(systemName: "sparkles").font(.largeTitle).foregroundStyle(Theme.gold)
                    Text(info.title).font(Theme.title(.title2)).foregroundStyle(Theme.ink)
                    Text(info.body).font(Theme.body()).multilineTextAlignment(.center).foregroundStyle(Theme.inkSoft)
                    Button(String(localized: "Got it"), action: done).buttonStyle(ChunkyButtonStyle())
                }
            }
            .padding(28)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}

/// VoiceOver-first controls: every available action as a labelled button.
struct AccessibleControls: View {
    @Environment(AppModel.self) private var app
    let context: GameContext
    let scene: GameScene?
    private var session: GameSession { context.session }

    var body: some View {
        VStack {
            Spacer()
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text(summary).font(Theme.body(.subheadline)).foregroundStyle(Theme.ink)
                    ForEach(actions, id: \.0) { item in
                        Button(item.1) { _ = scene?.perform(item.2) }
                            .buttonStyle(.bordered)
                            .accessibilityHint(Text(item.3))
                    }
                }
                .padding()
            }
            .frame(maxHeight: 300)
            .background(RoundedRectangle(cornerRadius: 18).fill(Theme.cream))
            .padding()
            .padding(.bottom, 90)
        }
    }

    private var summary: String {
        let open = session.state.slots.compactMap { $0 }.map { slot -> String in
            let spec = session.level.containers[slot.spec]
            return "\(L10n.rule(spec.rule, capacity: spec.capacity)) (\(slot.filled.count)/\(spec.capacity))"
        }
        let list = open.joined(separator: "; ")
        let inTray = session.state.tray.count, capacity = session.trayCapacity
        return String(localized: "Baskets: \(list). Tray: \(inTray) of \(capacity).")
    }

    private var actions: [(String, String, Move, String)] {
        var list: [(String, String, Move, String)] = []
        for c in session.level.compartments.indices where session.canOpen(c) {
            list.append(("o\(c)", String(localized: "Open furniture \(c + 1)"), .open(compartment: c), ""))
        }
        for s in session.level.stains.indices where session.canScrub(s) {
            list.append(("s\(s)", String(localized: "Scrub stain \(s + 1)"), .scrub(stain: s), ""))
        }
        for p in session.level.pieces.indices where session.isFree(p) {
            let name = L10n.kind(session.level.pieces[p].kind)
            let slots = session.acceptingSlots(for: p)
            let hint = slots.first.flatMap { session.state.slots[$0] }
                .map { L10n.rule(session.level.containers[$0.spec].rule, capacity: session.level.containers[$0.spec].capacity) }
                .map { destination in String(localized: "Goes to \(destination)") } ?? String(localized: "Goes to the tray")
            list.append(("p\(p)", String(localized: "Tuck \(name)"), .collect(piece: p, target: .auto), hint))
        }
        return list
    }
}
