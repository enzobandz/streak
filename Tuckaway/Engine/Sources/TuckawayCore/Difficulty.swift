import Foundation

/// Measures difficulty from actual play rather than from generation parameters.
///
/// The score combines:
///  * how often a simulated *casual* player (taps items that fit, otherwise random) wins,
///  * how often a simulated *careful* player (one-step planning) wins,
///  * reasoning depth (longest chain of items that must be cleared to reach another),
///  * search effort the solver needed and how close the best line comes to filling the tray.
public enum DifficultyAnalyzer {
    public static let casualRuns = 48
    public static let carefulRuns = 16

    public static func analyze(rules: Rules, solution: SolveResult, seed: UInt64) -> DifficultyMetrics {
        let level = rules.level
        var casualWins = 0, carefulWins = 0
        for i in 0..<casualRuns {
            if playout(rules: rules, seed: SeededRandom.derive(seed, UInt64(1000 + i)), careful: false) { casualWins += 1 }
        }
        for i in 0..<carefulRuns {
            if playout(rules: rules, seed: SeededRandom.derive(seed, UInt64(5000 + i)), careful: true) { carefulWins += 1 }
        }
        let casual = casualWins * 100 / casualRuns
        let careful = carefulWins * 100 / carefulRuns
        let start = rules.initialState()
        let blockedAtStart = (0..<rules.pieceCount).filter { !rules.isFree($0, in: start) }.count
        let depth = maxDepth(level)
        let flexible = level.containers.filter { $0.rule.isFlexible }.count
        let hidden = level.pieces.filter { $0.compartment >= 0 }.count
        let trayCap = min(level.trayCapacity, 12)
        let pressure = trayCap > 0 ? min(100, solution.peakTray * 100 / trayCap) : 0
        let effort = solution.nodes <= 1 ? 0 : min(100, Int((log2(Double(solution.nodes)) * 7).rounded()))

        var score = Double(100 - casual) * 0.50
        score += Double(100 - careful) * 0.20
        score += Double(min(depth, 10)) * 1.2
        score += Double(effort) * 0.10
        score += Double(pressure) * 0.08
        let s = max(0, min(100, Int(score.rounded())))
        return DifficultyMetrics(
            pieces: rules.pieceCount, containers: level.containers.count, distinctKinds: rules.kindIDs.count,
            maxDepth: depth, blockedAtStart: blockedAtStart, hiddenInCompartments: hidden,
            flexibleContainers: flexible, trayCapacity: level.trayCapacity, activeSlots: level.activeSlots,
            solverNodes: solution.nodes, peakTray: solution.peakTray, casualWinRate: casual,
            carefulWinRate: careful, score: s, tier: tier(for: s))
    }

    public static func tier(for score: Int) -> DifficultyTier {
        switch score {
        case ..<14: return .relaxed
        case ..<30: return .easy
        case ..<46: return .medium
        case ..<62: return .hard
        default: return .expert
        }
    }

    /// Longest chain of pieces/compartments that must be cleared before some piece is reachable.
    public static func maxDepth(_ level: Level) -> Int {
        var memo = [Int?](repeating: nil, count: level.pieces.count)
        var compMemo = [Int?](repeating: nil, count: level.compartments.count)
        func depth(_ p: Int, _ guardCount: Int) -> Int {
            if let d = memo[p] { return d }
            if guardCount > level.pieces.count + level.compartments.count { return 0 }
            var d = 0
            for b in level.pieces[p].blockers { d = max(d, depth(b, guardCount + 1) + 1) }
            let c = level.pieces[p].compartment
            if c >= 0 { d = max(d, compDepth(c, guardCount + 1) + 1) }
            memo[p] = d
            return d
        }
        func compDepth(_ c: Int, _ guardCount: Int) -> Int {
            if let d = compMemo[c] { return d }
            var d = 0
            for b in level.compartments[c].blockers { d = max(d, depth(b, guardCount + 1) + 1) }
            compMemo[c] = d
            return d
        }
        return level.pieces.indices.map { depth($0, 0) }.max() ?? 0
    }

    /// Heuristic value of a position for the careful player model.
    static func evaluate(_ rules: Rules, _ s: GameState) -> Int {
        switch s.outcome {
        case .won: return 100_000
        case .lost: return -100_000
        case .playing: break
        }
        var fitting = 0, soon = 0
        for p in 0..<rules.pieceCount where rules.isFree(p, in: s) {
            if rules.bestSlot(for: p, in: s) != nil { fitting += 1 }
            else if rules.neededSoon(p, in: s) <= 2 { soon += 1 }
        }
        let openable = (0..<rules.compartmentCount).filter { rules.canOpen($0, in: s) }.count
        let traySpace = max(0, rules.capacity(s) - s.tray.count)
        return s.completed * 40 + fitting * 12 + soon * 3 + openable * 6 + min(traySpace, 8) * 9
    }

    /// One simulated playthrough. Returns true on a win.
    public static func playout(rules: Rules, seed: UInt64, careful: Bool) -> Bool {
        var rng = SeededRandom(seed: seed)
        var s = rules.initialState()
        var steps = 0
        while s.outcome == .playing && steps < 4 * (rules.pieceCount + rules.compartmentCount) + 8 {
            steps += 1
            let openable = (0..<rules.compartmentCount).filter { rules.canOpen($0, in: s) }
            let free = rules.freePieces(in: s)
            let fitting = free.filter { rules.bestSlot(for: $0, in: s) != nil }
            let move: Move
            if let stain = (0..<rules.stainCount).first(where: { rules.canScrub($0, in: s) }) {
                move = .scrub(stain: stain) // scrubbing is free; every player does it
            } else if !openable.isEmpty && (careful || rng.chance(50) || free.isEmpty) {
                move = .open(compartment: rng.pick(openable))
            } else if !fitting.isEmpty && (careful || rng.chance(85)) {
                move = .collect(piece: rng.pick(fitting), target: .auto)
            } else if free.isEmpty {
                break
            } else if careful {
                // One-step lookahead: try parking each free item and keep the resulting
                // position with the most follow-up options and the emptiest tray.
                var best = free[0], bestValue = Int.min
                for p in free {
                    var t = s
                    guard (try? rules.apply(.collect(piece: p, target: .auto), to: &t)) != nil else { continue }
                    let value = evaluate(rules, t) * 4 + rng.int(4)
                    if value > bestValue { bestValue = value; best = p }
                }
                move = .collect(piece: best, target: .auto)
            } else {
                move = .collect(piece: rng.pick(free), target: .auto)
            }
            if (try? rules.apply(move, to: &s)) == nil { break }
        }
        return s.outcome == .won
    }
}
