import Foundation
import Observation

/// What a hint request found. Hints are computed by the solver from the *current* position,
/// so they are always correct - and honest when the position can no longer be won.
public enum HintResult: Equatable, Sendable {
    case move(Move)
    /// No winning line from here; undoing this many moves gets back to a winnable position.
    case undo(Int)
    /// Couldn't find a line within the time budget (very rare on huge levels).
    case unavailable
}

public enum TapResult: Equatable, Sendable {
    case applied([GameEvent])
    case refused(MoveError)
}

/// The live, observable state of one level being played. UI-framework independent:
/// SwiftUI/SpriteKit observe it, tests drive it directly.
@MainActor
@Observable
public final class GameSession {
    public let ref: LevelRef
    public let level: Level
    public let rules: Rules
    public let mode: GameMode
    public private(set) var state: GameState
    public private(set) var lastEvents: [GameEvent] = []
    public var shield: Bool
    public private(set) var hintsUsed = 0
    public private(set) var boostersUsed = 0
    public private(set) var undosUsed = 0
    public private(set) var elapsed = 0
    public let timeLimit: Int?
    public private(set) var pendingHint: HintResult? = nil

    private var history: [GameState] = []
    private var log: [Move] = []

    public init(ref: LevelRef, level: Level, mode: GameMode? = nil, shield: Bool = true) throws {
        self.ref = ref
        self.level = level
        self.rules = try Rules(level: level)
        self.mode = mode ?? ref.mode
        self.shield = shield && (mode ?? ref.mode) != .speed
        self.state = rules.initialState()
        self.timeLimit = (mode ?? ref.mode).rules.timed ? ProceduralLevels.speedTimeLimit(for: level) : nil
    }

    // MARK: - Queries

    public var outcome: Outcome { state.outcome }
    public var isFinished: Bool { state.outcome != .playing }
    public var moves: [Move] { log }
    public var trayCapacity: Int { rules.capacity(state) }

    public func isFree(_ piece: Int) -> Bool { rules.isFree(piece, in: state) }
    public func canOpen(_ c: Int) -> Bool { rules.canOpen(c, in: state) }
    public func canScrub(_ s: Int) -> Bool { rules.canScrub(s, in: state) }
    public func acceptingSlots(for piece: Int) -> [Int] { rules.acceptingSlots(for: piece, in: state) }

    /// Fraction of the room tidied, for the progressive "glow-up" of the room.
    public var tidyProgress: Double {
        let total = level.pieces.count + level.stains.count + level.compartments.count
        guard total > 0 else { return 1 }
        var done = state.removed.count - state.tray.count
        done += state.scrubbed.nonzeroBitCount + state.opened.nonzeroBitCount
        return min(1, max(0, Double(done) / Double(total)))
    }

    public var undoLimit: Int? { mode.rules.undoLimit }
    public var canUndo: Bool {
        guard !history.isEmpty else { return false }
        if let limit = undoLimit { return undosUsed < limit }
        return true
    }

    // MARK: - Actions

    /// Tap: wipes a grimy item first, otherwise tucks it into the best container (or the tray).
    @discardableResult
    public func tap(piece: Int) -> TapResult {
        guard piece >= 0, piece < level.pieces.count else { return .refused(.noSuchPiece) }
        if rules.grimy[piece] && !state.isWiped(piece) && rules.isFree(piece, in: state) {
            return perform(.wipe(piece: piece))
        }
        return perform(.collect(piece: piece, target: .auto))
    }

    /// Drag & drop onto a specific container (or the tray: slot nil).
    @discardableResult
    public func drop(piece: Int, onSlot slot: Int?) -> TapResult {
        if let slot { return perform(.collect(piece: piece, target: .slot(slot))) }
        if rules.bestSlot(for: piece, in: state) != nil { return perform(.collect(piece: piece, target: .auto)) }
        return perform(.collect(piece: piece, target: .tray))
    }

    @discardableResult public func open(compartment c: Int) -> TapResult { perform(.open(compartment: c)) }
    @discardableResult public func scrub(stain s: Int) -> TapResult { perform(.scrub(stain: s)) }

    @discardableResult
    public func perform(_ move: Move) -> TapResult {
        var next = state
        do {
            let events = try rules.apply(move, to: &next, shield: shield, autoWipe: true)
            history.append(state)
            log.append(move)
            state = next
            lastEvents = events
            pendingHint = nil
            return .applied(events)
        } catch let e as MoveError {
            return .refused(e)
        } catch {
            return .refused(.gameOver)
        }
    }

    @discardableResult
    public func undo() -> Bool {
        guard canUndo, let previous = history.popLast() else { return false }
        _ = log.popLast()
        state = previous
        undosUsed += 1
        lastEvents = []
        pendingHint = nil
        return true
    }

    public func restart() {
        state = rules.initialState()
        history.removeAll()
        log.removeAll()
        lastEvents = []
        pendingHint = nil
        elapsed = 0
    }

    /// Optional booster. The caller deducts it from the player's inventory on `true`.
    public func useBooster(_ b: BoosterKind) -> Bool {
        guard mode.rules.boostersAllowed, state.outcome == .playing else { return false }
        if b == .magnet && state.slots.allSatisfy({ $0 == nil }) { return false }
        guard case .applied = perform(.booster(b)) else { return false }
        boostersUsed += 1
        return true
    }

    /// "Continue with an extra slot" after the tray filled up (offered for coins or a rewarded ad).
    public func continueWithExtraSlot() -> Bool {
        switch state.outcome {
        case .lost(.trayOverflow):
            guard let previous = history.popLast() else { return false }
            _ = log.popLast()
            state = previous
        case .lost(.noRoom): break
        default: return false
        }
        let r = perform(.booster(.extraSlot))
        if case .applied = r { boostersUsed += 1; return true }
        return false
    }

    /// Speed mode clock. Call once per second while the level is on screen and the app is active.
    public func tick(seconds: Int = 1) {
        guard state.outcome == .playing else { return }
        elapsed += seconds
        if let limit = timeLimit, elapsed >= limit {
            lastEvents = rules.timeUp(&state)
        }
    }

    public var secondsRemaining: Int? { timeLimit.map { max(0, $0 - elapsed) } }

    /// Computes a hint off the main actor and stores it in `pendingHint`.
    public func requestHint(budget: Int = 25_000) async -> HintResult {
        guard mode.rules.hintsAllowed, state.outcome == .playing else { return .unavailable }
        let rules = self.rules, current = self.state, past = Array(history.suffix(40).reversed())
        let result = await Task.detached(priority: .userInitiated) { () -> HintResult in
            let solver = Solver(rules: rules, budget: budget)
            let r = solver.solve(from: current)
            if r.solved, let first = r.moves.first { return .move(first) }
            let quick = Solver(rules: rules, budget: max(2_000, budget / 8))
            for (i, s) in past.enumerated() where quick.solve(from: s).solved { return .undo(i + 1) }
            return .unavailable
        }.value
        if case .move = result { hintsUsed += 1 }
        pendingHint = result
        return result
    }

    // MARK: - Results & persistence

    public func result() -> LevelResult {
        var collected: [String: Int] = [:]
        for p in level.pieces.indices where state.isRemoved(p) && !state.tray.contains(p) {
            collected[level.pieces[p].kind, default: 0] += 1
        }
        var reason: LossReason? = nil
        if case .lost(let r) = state.outcome { reason = r }
        return LevelResult(ref: ref, won: state.outcome == .won, lossReason: reason, moves: state.moveCount,
                           seconds: elapsed, peakTray: state.peakTray, trayCapacity: level.trayCapacity,
                           hintsUsed: hintsUsed, boostersUsed: boostersUsed, undosUsed: undosUsed,
                           tier: level.metrics?.tier ?? .easy, collected: collected, environment: level.environment)
    }

    public func savedRun() -> SavedRun {
        SavedRun(ref: ref, moves: log, bonusTray: state.bonusTray, seconds: elapsed, hintsUsed: hintsUsed,
                 boostersUsed: boostersUsed, undosUsed: undosUsed)
    }

    /// Restores a run by replaying its moves. Returns nil if the save doesn't match the level.
    public static func restore(_ run: SavedRun, level: Level, shield: Bool) -> GameSession? {
        guard let session = try? GameSession(ref: run.ref, level: level, shield: false) else { return nil }
        for m in run.moves {
            guard case .applied = session.perform(m) else { return nil }
        }
        session.shield = shield
        session.hintsUsed = run.hintsUsed
        session.boostersUsed = run.boostersUsed
        session.undosUsed = run.undosUsed
        session.elapsed = run.seconds
        session.lastEvents = []
        return session
    }
}
