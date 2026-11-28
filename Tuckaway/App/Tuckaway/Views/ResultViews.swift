import SwiftUI
import TuckawayCore

struct ResultsView: View {
    @Environment(AppModel.self) private var app
    let context: GameContext
    let reward: RewardSummary
    let before: UIImage?
    let after: UIImage?
    @State private var shownStars = 0
    @State private var doubled = false

    var body: some View {
        ScrollView {
            Card {
                VStack(spacing: 14) {
                    Text("Room tidied!").font(Theme.title(.title)).foregroundStyle(Theme.ink)
                    if context.session.mode != .zen {
                        HStack(spacing: 10) {
                            ForEach(0..<3, id: \.self) { i in
                                Image(i < shownStars ? "ui_star" : "ui_star_empty")
                                    .resizable().frame(width: 52, height: 52)
                                    .scaleEffect(i < shownStars ? 1 : 0.8)
                            }
                        }
                        .accessibilityElement()
                        .accessibilityLabel(Text("\(reward.stars) of 3 stars"))
                        starExplainer
                    }
                    if let before, let after { BeforeAfter(before: before, after: after) }
                    HStack(spacing: 14) {
                        CounterPill(image: "ui_coin", value: reward.coins * (doubled ? 2 : 1))
                        Label("+\(reward.xp) XP", systemImage: "arrow.up.circle.fill").font(Theme.body(.headline)).foregroundStyle(Theme.sky)
                    }
                    if let lvl = reward.leveledUpTo {
                        Text("Level up! You're now level \(lvl).").font(Theme.body(.headline)).foregroundStyle(Theme.leaf)
                    }
                    if !reward.newDiscoveries.isEmpty { discoveries }
                    ForEach(reward.newAchievements, id: \.self) { a in
                        Label(String(localized: "Achievement unlocked"), systemImage: "rosette").font(Theme.body(.subheadline)).foregroundStyle(Theme.accentDeep)
                            .accessibilityLabel(Text("Achievement unlocked: \(a)"))
                    }
                    if !reward.completedMissions.isEmpty {
                        Label(String(localized: "Daily mission complete!"), systemImage: "checkmark.seal.fill").foregroundStyle(Theme.leaf)
                    }
                    if reward.weeklyCompleted {
                        Label(String(localized: "Weekly challenge complete!"), systemImage: "calendar.badge.checkmark").foregroundStyle(Theme.leaf)
                    }
                    if reward.coins > 0 && !doubled && app.rewardedAvailable {
                        Button {
                            app.watchRewarded(.doubleCoins) {
                                app.save.profile.coins += reward.coins
                                doubled = true
                            }
                        } label: { Label(String(localized: "Watch an ad to double coins (optional)"), systemImage: "play.rectangle") }
                            .buttonStyle(.bordered)
                    }
                    buttons
                }
            }
            .padding(20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .task {
            for i in 1...max(1, reward.stars) where reward.stars > 0 {
                try? await Task.sleep(for: .milliseconds(app.reduceMotion ? 50 : 260))
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { shownStars = i }
                app.audio.play("star", volume: 0.7)
            }
            if reward.leveledUpTo != nil { app.audio.play("level_up") }
        }
    }

    private var starExplainer: some View {
        let r = context.session.result()
        return VStack(alignment: .leading, spacing: 4) {
            Label(String(localized: "Room finished"), systemImage: "checkmark.circle.fill").foregroundStyle(Theme.leaf)
            Label(String(localized: "Tray never more than half full"), systemImage: r.peakTray * 2 <= r.trayCapacity ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(r.peakTray * 2 <= r.trayCapacity ? Theme.leaf : Theme.inkSoft)
            Label(String(localized: "No hints or boosters"), systemImage: r.hintsUsed + r.boostersUsed == 0 ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(r.hintsUsed + r.boostersUsed == 0 ? Theme.leaf : Theme.inkSoft)
        }
        .font(Theme.body(.footnote))
    }

    private var discoveries: some View {
        VStack(spacing: 6) {
            Text("New in your collection").font(Theme.body(.subheadline)).foregroundStyle(Theme.inkSoft)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(reward.newDiscoveries, id: \.self) { k in
                        VStack {
                            Image("obj_\(k)").resizable().frame(width: 48, height: 48)
                            Text(L10n.kind(k)).font(.caption2).lineLimit(1)
                        }
                        .frame(width: 70)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            if case .pack(.classic, let i) = context.session.ref, i + 1 < PackID.classic.levelCount {
                Button(String(localized: "Next room")) { next(.pack(.classic, index: i + 1)) }.buttonStyle(ChunkyButtonStyle())
            } else if case .endless = context.session.ref {
                Button(String(localized: "Keep going")) { next(app.endlessRef()) }.buttonStyle(ChunkyButtonStyle())
            } else if case .pack(let pack, let i) = context.session.ref, i + 1 < pack.levelCount {
                Button(String(localized: "Next")) { next(.pack(pack, index: i + 1)) }.buttonStyle(ChunkyButtonStyle())
            } else if case .zen = context.session.ref {
                Button(String(localized: "Another calm room")) { next(app.newZen()) }.buttonStyle(ChunkyButtonStyle())
            }
            HStack {
                if let before, let after {
                    ShareLink(item: Image(uiImage: ShareCard.render(before: before, after: after, title: context.title)),
                              preview: SharePreview(String(localized: "My Tuckaway glow-up"), image: Image(uiImage: after))) {
                        Label(String(localized: "Share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.bordered)
                }
                Button(String(localized: "Home")) { close() }.buttonStyle(.bordered)
            }
        }
    }

    private func next(_ ref: LevelRef) {
        let ctx = context
        app.leave(ctx)
        app.maybeShowInterstitial(after: ctx)
        Task { await app.start(ref) }
    }

    private func close() {
        let ctx = context
        app.leave(ctx)
        app.maybeShowInterstitial(after: ctx)
    }
}

/// Side-by-side before/after of the room.
struct BeforeAfter: View {
    let before: UIImage
    let after: UIImage
    var body: some View {
        HStack(spacing: 8) {
            labeled(before, String(localized: "Before"))
            Image(systemName: "arrow.right").foregroundStyle(Theme.inkSoft)
            labeled(after, String(localized: "After"))
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Before and after photos of the room"))
    }
    private func labeled(_ img: UIImage, _ title: String) -> some View {
        VStack(spacing: 4) {
            Image(uiImage: img).resizable().scaledToFill().frame(width: 110, height: 170).clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))
            Text(title).font(Theme.body(.caption)).foregroundStyle(Theme.inkSoft)
        }
    }
}

enum ShareCard {
    /// A share image: before/after with the game's name. Contains no personal data.
    @MainActor
    static func render(before: UIImage, after: UIImage, title: String) -> UIImage {
        let view = VStack(spacing: 16) {
            Text("Tuckaway").font(.system(size: 54, weight: .heavy, design: .rounded)).foregroundStyle(Theme.ink)
            HStack(spacing: 18) {
                Image(uiImage: before).resizable().scaledToFill().frame(width: 420, height: 700).clipped().clipShape(RoundedRectangle(cornerRadius: 28))
                Image(uiImage: after).resizable().scaledToFill().frame(width: 420, height: 700).clipped().clipShape(RoundedRectangle(cornerRadius: 28))
            }
            Text(title).font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(Theme.inkSoft)
        }
        .padding(40)
        .background(Color(red: 1.0, green: 0.93, blue: 0.84))
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        return renderer.uiImage ?? after
    }
}

struct LossView: View {
    @Environment(AppModel.self) private var app
    let context: GameContext
    let reason: LossReason
    let onUndo: () -> Void
    let onContinue: () -> Void

    var body: some View {
        Card {
            VStack(spacing: 14) {
                Image(systemName: reason == .timeUp ? "stopwatch" : "tray.full.fill").font(.system(size: 44)).foregroundStyle(Theme.accent)
                Text(reason == .timeUp ? String(localized: "Time's up") : String(localized: "The tray is full"))
                    .font(Theme.title(.title2)).foregroundStyle(Theme.ink)
                Text(explanation).font(Theme.body()).multilineTextAlignment(.center).foregroundStyle(Theme.inkSoft)
                if reason != .timeUp && context.session.canUndo {
                    Button(String(localized: "Undo last move (free)"), action: onUndo).buttonStyle(ChunkyButtonStyle(color: Theme.leaf))
                }
                if reason != .timeUp && context.session.mode.rules.boostersAllowed {
                    let cost = Economy.boosterCost[.extraSlot] ?? 90
                    Button(String(localized: "Continue with +1 tray slot (\(cost) coins)")) {
                        if app.profile.boosters[.extraSlot, default: 0] > 0 || app.buy(.extraSlot) {
                            app.save.profile.boosters[.extraSlot, default: 0] -= 1
                            onContinue()
                        }
                    }
                    .buttonStyle(.bordered)
                    .disabled(app.profile.coins < cost && (app.profile.boosters[.extraSlot] ?? 0) == 0)
                    if app.rewardedAvailable {
                        Button(String(localized: "Watch an ad for +1 slot (optional)")) {
                            app.watchRewarded(.continueWithExtraSlot) { onContinue() }
                        }
                        .buttonStyle(.bordered)
                    }
                }
                HStack {
                    Button(String(localized: "Try again")) {
                        let ref = context.session.ref
                        app.leave(context)
                        Task { await app.start(ref) }
                    }
                    .buttonStyle(ChunkyButtonStyle())
                    Button(String(localized: "Home")) { app.leave(context) }.buttonStyle(.bordered)
                }
            }
        }
        .padding(24)
    }

    private var explanation: String {
        switch reason {
        case .trayOverflow, .noRoom:
            return String(localized: "Nothing left on the field fits an open basket, and the tray has no space. Every room can be finished with the starting tray, so a different order will work. Undo is always free.")
        case .timeUp:
            return String(localized: "Speed Tidy is just for fun. Try again, or relax in Zen.")
        }
    }
}

struct PauseMenu: View {
    @Environment(AppModel.self) private var app
    let context: GameContext
    let onResume: () -> Void
    let onRestart: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea().onTapGesture(perform: onResume)
            Card {
                VStack(spacing: 14) {
                    Text("Paused").font(Theme.title(.title2)).foregroundStyle(Theme.ink)
                    Toggle(String(localized: "Mistake Shield"), isOn: Binding(
                        get: { context.session.shield },
                        set: { v in context.session.shield = v; app.updateSettings { $0.mistakeShield = v } }))
                    Toggle(String(localized: "Sound effects"), isOn: Binding(
                        get: { !app.save.settings.silentMode },
                        set: { v in app.updateSettings { $0.silentMode = !v } }))
                    Button(String(localized: "Resume"), action: onResume).buttonStyle(ChunkyButtonStyle())
                    HStack {
                        Button(String(localized: "Restart"), action: onRestart).buttonStyle(.bordered)
                        Button(String(localized: "Home")) { app.leave(context) }.buttonStyle(.bordered)
                    }
                }
                .font(Theme.body())
                .tint(Theme.leaf)
            }
            .padding(30)
        }
    }
}

struct BoosterShopSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let booster: BoosterKind

    var body: some View {
        let cost = Economy.boosterCost[booster] ?? 100
        VStack(spacing: 16) {
            Image(systemName: booster == .magnet ? "sparkle.magnifyingglass" : "plus.square.on.square").font(.system(size: 48)).foregroundStyle(Theme.accent)
            Text(booster == .magnet ? String(localized: "Tidy Magnet") : String(localized: "Extra Tray Slot")).font(Theme.title(.title2))
            Text(booster == .magnet ? String(localized: "Fills the best open basket with matching items from anywhere in the room, even buried ones. Used once.")
                                    : String(localized: "Adds one tray slot for this level only. It doesn't carry over to other levels."))
                .multilineTextAlignment(.center).foregroundStyle(Theme.inkSoft)
            Text("Boosters are always optional: every level can be finished without them.").font(.footnote).foregroundStyle(Theme.inkSoft)
            CounterPill(image: "ui_coin", value: app.profile.coins)
            Button(String(localized: "Buy for \(cost) coins")) {
                if app.buy(booster) { app.audio.play("coin"); dismiss() }
            }
            .buttonStyle(ChunkyButtonStyle())
            .disabled(app.profile.coins < cost)
            Button(String(localized: "Not now")) { dismiss() }
        }
        .padding(28)
        .presentationDetents([.medium])
    }
}
