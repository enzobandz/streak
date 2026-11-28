import Foundation

public struct ValidationReport: Sendable {
    public var errors: [String] = []
    public var solution: [Move]? = nil
    public var metrics: DifficultyMetrics? = nil
    public var isValid: Bool { errors.isEmpty && solution != nil }
}

/// Rejects any level that is impossible, unfair, ambiguous or malformed.
///
/// Checks (each failure is a hard rejection):
///  1. Every piece references a known object; every container rule references a known
///     kind/category/material; material bins only use binnable materials and only receive
///     objects whose material is unambiguous.
///  2. Item counts balance container capacities exactly, and a perfect assignment of items to
///     containers exists (bipartite matching), so no container can be impossible to fill.
///  3. Blocking relations form a DAG (no circular dependencies), only point to pieces drawn
///     above, and every piece and compartment is reachable.
///  4. Tray capacity is at least 3; at least 3 actions are available at the start.
///  5. Geometry: pieces lie inside the field and no two pieces are stacked at the same spot.
///  6. The independent solver finds a winning line *without boosters, ads or purchases*, and
///     that line replays cleanly through the rules engine to a win.
public struct LevelValidator: Sendable {
    public let catalog: Catalog
    public let solverBudget: Int

    public init(catalog: Catalog = .shared, solverBudget: Int = 60_000) {
        self.catalog = catalog
        self.solverBudget = solverBudget
    }

    public func validate(_ level: Level, measure: Bool = true) -> ValidationReport {
        var r = ValidationReport()
        func fail(_ s: String) { r.errors.append(s) }

        // 1. References
        for (i, p) in level.pieces.enumerated() where catalog.kind(p.kind) == nil { fail("piece \(i): unknown kind \(p.kind)") }
        for (i, c) in level.containers.enumerated() {
            if c.capacity < 1 || c.capacity > 6 { fail("container \(i): capacity \(c.capacity)") }
            switch c.rule {
            case .kind(let k): if catalog.kind(k) == nil { fail("container \(i): unknown kind \(k)") }
            case .category(let cat): if catalog.category(cat) == nil { fail("container \(i): unknown category \(cat)") }
            case .material(let m):
                if catalog.material(m)?.binnable != true { fail("container \(i): material \(m) not binnable") }
            case .set(let cats):
                if Set(cats).count != cats.count { fail("container \(i): repeated set category") }
                if cats.count != c.capacity { fail("container \(i): set size \(cats.count) != capacity \(c.capacity)") }
                for cat in cats where catalog.category(cat) == nil { fail("container \(i): unknown category \(cat)") }
            }
        }
        if catalog.environment(level.environment) == nil { fail("unknown environment \(level.environment)") }
        guard r.errors.isEmpty else { return r }

        // 2. Balance + assignment
        if level.totalCapacity != level.pieces.count {
            fail("pieces \(level.pieces.count) != capacity \(level.totalCapacity)")
        }
        if !perfectAssignmentExists(level) { fail("no assignment of items to containers fills every container") }

        // 3. Dependencies
        let n = level.pieces.count
        for (i, p) in level.pieces.enumerated() {
            for b in p.blockers {
                if b < 0 || b >= n || b == i { fail("piece \(i): bad blocker \(b)"); continue }
                if level.pieces[b].layer <= p.layer { fail("piece \(i): blocker \(b) is not drawn above it") }
                if p.compartment >= 0 && level.pieces[b].compartment != p.compartment { fail("piece \(i): blocked from outside its compartment") }
            }
            if p.compartment >= level.compartments.count { fail("piece \(i): bad compartment") }
        }
        for (c, comp) in level.compartments.enumerated() {
            for b in comp.blockers where b < 0 || b >= n || level.pieces[b].compartment == c {
                fail("compartment \(c): bad blocker \(b)")
            }
            for p in comp.contents where p < 0 || p >= n || level.pieces[p].compartment != c {
                fail("compartment \(c): contents mismatch \(p)")
            }
        }
        for (i, st) in level.stains.enumerated() {
            for b in st.blockers where b < 0 || b >= n || level.pieces[b].compartment >= 0 { fail("stain \(i): bad blocker \(b)") }
        }
        if !isAcyclic(level) { fail("circular dependency between items/compartments") }
        let layers = level.pieces.map { $0.layer }
        if Set(layers).count != layers.count { fail("duplicate draw layers") }

        // 4/5. Fairness + geometry
        if level.trayCapacity < 3 { fail("tray capacity \(level.trayCapacity) < 3") }
        if level.activeSlots < 1 { fail("no active container slots") }
        for (i, p) in level.pieces.enumerated() where p.x < 0 || p.x > 1000 || p.y < 0 || p.y > 1000 {
            fail("piece \(i) out of bounds")
        }
        var spots = Set<Int>()
        for p in level.pieces where p.compartment < 0 {
            if !spots.insert(p.x * 1001 + p.y).inserted { fail("two pieces stacked at the same spot") }
        }
        guard r.errors.isEmpty else { return r }

        guard let rules = try? Rules(level: level, catalog: catalog) else { fail("rules compile failed"); return r }
        let start = rules.initialState()
        let initialActions = rules.freePieces(in: start).count + (0..<rules.compartmentCount).filter { rules.canOpen($0, in: start) }.count
        if initialActions < min(3, n) { fail("only \(initialActions) actions available at start") }
        guard r.errors.isEmpty else { return r }

        // 6. Solve + replay
        let result = Solver(rules: rules, budget: solverBudget).solve()
        guard result.solved else {
            fail(result.budgetExhausted ? "solver budget exhausted (treated as unsolvable)" : "unsolvable")
            return r
        }
        guard let end = Solver.replay(result.moves, rules: rules), end.outcome == .won else {
            fail("solution failed to replay")
            return r
        }
        r.solution = result.moves
        if measure {
            r.metrics = DifficultyAnalyzer.analyze(rules: rules, solution: result, seed: level.seed)
        }
        return r
    }

    /// Bipartite matching (Kuhn's algorithm) between pieces and container item-slots.
    func perfectAssignmentExists(_ level: Level) -> Bool {
        var slotRules: [(ContainerRule, String?)] = [] // (rule, set category for set slots)
        for c in level.containers {
            if case .set(let cats) = c.rule {
                for cat in cats { slotRules.append((c.rule, cat)) }
            } else {
                for _ in 0..<c.capacity { slotRules.append((c.rule, nil)) }
            }
        }
        guard slotRules.count == level.pieces.count else { return false }
        let infos = level.pieces.map { catalog.kind($0.kind)! }
        func fits(_ p: Int, _ s: Int) -> Bool {
            let k = infos[p]
            switch slotRules[s].0 {
            case .kind(let id): return k.id == id
            case .category(let c): return k.category == c
            case .material(let m): return k.material == m && k.materialBinnable
            case .set: return k.category == slotRules[s].1
            }
        }
        var adjacency = [[Int]](repeating: [], count: infos.count)
        for p in infos.indices { for s in slotRules.indices where fits(p, s) { adjacency[p].append(s) } }
        var matchOfSlot = [Int](repeating: -1, count: slotRules.count)
        func augment(_ p: Int, _ seen: inout [Bool]) -> Bool {
            for s in adjacency[p] where !seen[s] {
                seen[s] = true
                if matchOfSlot[s] < 0 || augment(matchOfSlot[s], &seen) { matchOfSlot[s] = p; return true }
            }
            return false
        }
        for p in infos.indices {
            var seen = [Bool](repeating: false, count: slotRules.count)
            if !augment(p, &seen) { return false }
        }
        return true
    }

    /// Kahn's algorithm over pieces + compartments.
    func isAcyclic(_ level: Level) -> Bool {
        let n = level.pieces.count, m = level.compartments.count
        var indegree = [Int](repeating: 0, count: n + m)
        var edges = [[Int]](repeating: [], count: n + m)
        for (i, p) in level.pieces.enumerated() {
            for b in p.blockers where b >= 0 && b < n { edges[b].append(i); indegree[i] += 1 }
            if p.compartment >= 0 && p.compartment < m { edges[n + p.compartment].append(i); indegree[i] += 1 }
        }
        for (c, comp) in level.compartments.enumerated() {
            for b in comp.blockers where b >= 0 && b < n { edges[b].append(n + c); indegree[n + c] += 1 }
        }
        var queue = (0..<(n + m)).filter { indegree[$0] == 0 }
        var seen = 0
        while let x = queue.popLast() {
            seen += 1
            for y in edges[x] { indegree[y] -= 1; if indegree[y] == 0 { queue.append(y) } }
        }
        return seen == n + m
    }
}
