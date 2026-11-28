import Foundation

public struct SolveResult: Sendable {
    public let solved: Bool
    /// Winning move sequence from the start state (empty if unsolved).
    public let moves: [Move]
    /// Search nodes expanded.
    public let nodes: Int
    /// True when the search ran out of budget (result is then "unknown", not "impossible").
    public let budgetExhausted: Bool
    /// Highest tray occupancy along the found solution.
    public let peakTray: Int
}

/// Independent exhaustive-with-pruning solver.
///
/// Soundness: a level is only reported solvable together with a concrete move list, and
/// callers (`LevelValidator`) replay that list through `Rules` from a fresh state. Pruning
/// (dominance rules below) can only make the solver miss solutions, never invent one, so a
/// pruning mistake can at worst reject a good level - it can never ship a bad one.
///
/// Dominance rules applied without branching:
///  * Opening an openable compartment (free, only reveals items).
///  * Collecting a free item into an open container whose rule is that exact object type.
/// Branching is over the remaining choices: flexible-container placements and which item to
/// park in the tray. Interchangeable leaf items of the same kind are tried only once.
public struct Solver: Sendable {
    public let rules: Rules
    public let budget: Int

    public init(rules: Rules, budget: Int = 60_000) {
        self.rules = rules
        self.budget = budget
    }

    public func solve() -> SolveResult { solve(from: rules.initialState()) }

    public func solve(from start: GameState) -> SolveResult {
        let search = Search(rules: rules, budget: budget)
        if start.outcome == .won { return SolveResult(solved: true, moves: [], nodes: 0, budgetExhausted: false, peakTray: start.peakTray) }
        guard start.outcome == .playing else {
            return SolveResult(solved: false, moves: [], nodes: 0, budgetExhausted: false, peakTray: start.peakTray)
        }
        let ok = search.dfs(start)
        return SolveResult(solved: ok, moves: ok ? search.path : [], nodes: search.nodes,
                           budgetExhausted: search.budgetHit, peakTray: ok ? search.peak : 0)
    }

    /// The first move of a verified solution from `state`, for hints.
    public func hint(from state: GameState) -> Move? {
        let r = solve(from: state)
        return r.solved ? r.moves.first : nil
    }

    /// Replays `moves` from the start state; returns the final state, or nil if any move is illegal.
    public static func replay(_ moves: [Move], rules: Rules) -> GameState? {
        var s = rules.initialState()
        for m in moves {
            do { try rules.apply(m, to: &s) } catch { return nil }
        }
        return s
    }
}

private final class Search {
    let rules: Rules
    let budget: Int
    var visited = Set<Rules.Key>()
    var nodes = 0
    var budgetHit = false
    var path: [Move] = []
    var peak = 0
    let compartmentsBlockedBy: [[Int]]

    init(rules: Rules, budget: Int) {
        self.rules = rules
        self.budget = budget
        var cb = Array(repeating: [Int](), count: rules.pieceCount)
        for (c, blockers) in rules.compartmentBlockers.enumerated() {
            for b in blockers { cb[b].append(c) }
        }
        compartmentsBlockedBy = cb
        visited.reserveCapacity(min(budget, 1 << 16))
    }

    func dfs(_ start: GameState) -> Bool {
        var s = start
        let mark = path.count
        applyForced(&s)
        if s.outcome == .won { peak = s.peakTray; return true }
        guard s.outcome == .playing else { rewind(mark); return false }
        nodes += 1
        if nodes > budget { budgetHit = true; rewind(mark); return false }
        guard visited.insert(rules.key(s)).inserted else { rewind(mark); return false }

        for m in branchMoves(s) {
            var t = s
            guard (try? rules.apply(m, to: &t)) != nil else { continue }
            path.append(m)
            if dfs(t) { return true }
            path.removeLast()
            if budgetHit { break }
        }
        rewind(mark)
        return false
    }

    private func rewind(_ mark: Int) {
        if path.count > mark { path.removeLast(path.count - mark) }
    }

    private func applyForced(_ s: inout GameState) {
        var progress = true
        while progress && s.outcome == .playing {
            progress = false
            for st in 0..<rules.stainCount where rules.canScrub(st, in: s) {
                let m = Move.scrub(stain: st)
                if (try? rules.apply(m, to: &s)) != nil { path.append(m); progress = true }
                if s.outcome != .playing { return }
            }
            for c in 0..<rules.compartmentCount where rules.canOpen(c, in: s) {
                let m = Move.open(compartment: c)
                if (try? rules.apply(m, to: &s)) != nil { path.append(m); progress = true }
                if s.outcome != .playing { return }
            }
            for p in 0..<rules.pieceCount where rules.isFree(p, in: s) {
                guard let slot = rules.bestSlot(for: p, in: s), let open = s.slots[slot], rules.isKindRule(open.spec) else { continue }
                let m = Move.collect(piece: p, target: .slot(slot))
                if (try? rules.apply(m, to: &s)) != nil { path.append(m); progress = true }
                if s.outcome != .playing { return }
            }
        }
    }

    private func unlockValue(_ p: Int, _ s: GameState) -> Int {
        var v = 0
        for d in rules.dependents[p] where !s.removed.contains(d) {
            var othersGone = true
            for b in rules.blockers[d] where b != p && !s.removed.contains(b) { othersGone = false; break }
            v += othersGone ? 3 : 1
        }
        for c in compartmentsBlockedBy[p] where !s.isOpened(c) { v += 2 * max(1, rules.level.compartments[c].contents.count) }
        return v
    }

    private func branchMoves(_ s: GameState) -> [Move] {
        var placements: [(Int, Move)] = []
        var trayMoves: [(Int, Move)] = []
        var seenLeafKinds = Set<Int>()
        let traySpace = s.tray.count < rules.capacity(s)
        for p in 0..<rules.pieceCount where rules.isFree(p, in: s) {
            let slots = rules.acceptingSlots(for: p, in: s)
            if !slots.isEmpty {
                for sl in slots {
                    placements.append((rules.specs[s.slots[sl]!.spec].priority * 10 - unlockValue(p, s), .collect(piece: p, target: .slot(sl))))
                }
            } else if traySpace {
                let unlock = unlockValue(p, s)
                if unlock == 0 {
                    // Interchangeable leaves of one kind lead to identical futures.
                    if !seenLeafKinds.insert(rules.kindOf[p]).inserted { continue }
                }
                let soon = rules.neededSoon(p, in: s)
                trayMoves.append((min(soon, 50) * 4 - unlock * 3, .collect(piece: p, target: .tray)))
            }
        }
        placements.sort { $0.0 < $1.0 }
        trayMoves.sort { $0.0 < $1.0 }
        return placements.map { $0.1 } + trayMoves.map { $0.1 }
    }
}
