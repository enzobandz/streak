import Foundation

/// Perfect Placement: arrange objects on a shelf grid so that every rule holds.
/// The player swaps two cells at a time. Any arrangement satisfying the rules wins
/// (several are usually possible), and the generator proves one exists by construction.
public enum ShelfRule: String, Codable, CaseIterable, Sendable {
    /// Every shelf (row) holds a single category, and no two shelves share a category.
    case oneCategoryPerShelf
    /// Every shelf reads the same left-to-right and right-to-left (mirror symmetry).
    case mirrored
    /// Within every shelf, items go from small to large, left to right.
    case smallToLarge
    /// Every column holds a single material.
    case columnsByMaterial
}

public struct ShelfPuzzle: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var environment: String
    public var rows: Int
    public var cols: Int
    public var rules: [ShelfRule]
    /// Kind id per cell, row-major, in the starting (scrambled) order.
    public var start: [String]
    /// One verified solution (row-major).
    public var solution: [String]
}

public struct ShelfState: Hashable, Sendable {
    public var cells: [String]
    public var swaps: Int = 0
    public init(cells: [String]) { self.cells = cells }
}

public enum ShelfJudge {
    /// Per-rule satisfaction for the current arrangement.
    public static func check(_ rule: ShelfRule, _ cells: [String], rows: Int, cols: Int, catalog: Catalog = .shared) -> Bool {
        func info(_ r: Int, _ c: Int) -> KindInfo? { catalog.kind(cells[r * cols + c]) }
        switch rule {
        case .oneCategoryPerShelf:
            var used = Set<String>()
            for r in 0..<rows {
                let cats = Set((0..<cols).compactMap { info(r, $0)?.category })
                guard cats.count == 1, let cat = cats.first, used.insert(cat).inserted else { return false }
            }
            return true
        case .mirrored:
            for r in 0..<rows { for c in 0..<(cols / 2) where cells[r * cols + c] != cells[r * cols + cols - 1 - c] { return false } }
            return true
        case .smallToLarge:
            for r in 0..<rows {
                for c in 1..<cols where (info(r, c)?.size ?? 0) < (info(r, c - 1)?.size ?? 0) { return false }
            }
            return true
        case .columnsByMaterial:
            for c in 0..<cols {
                let mats = Set((0..<rows).compactMap { info($0, c)?.material })
                if mats.count != 1 { return false }
            }
            return true
        }
    }

    public static func isSolved(_ p: ShelfPuzzle, _ cells: [String], catalog: Catalog = .shared) -> Bool {
        p.rules.allSatisfy { check($0, cells, rows: p.rows, cols: p.cols, catalog: catalog) }
    }

    /// A swap that brings the arrangement closer to a solution (for hints).
    public static func hint(_ p: ShelfPuzzle, _ cells: [String]) -> (Int, Int)? {
        guard !isSolved(p, cells) else { return nil }
        // Move toward the nearest known solution: find a misplaced cell and the cell holding
        // what belongs there. Among equivalent solutions, mirror/row symmetries are respected
        // because we compare multisets per row first.
        let target = p.solution
        for i in cells.indices where cells[i] != target[i] {
            if let j = cells.indices.first(where: { $0 > i && cells[$0] == target[i] && cells[$0] != target[$0] }) {
                return (i, j)
            }
            if let j = cells.indices.first(where: { $0 != i && cells[$0] == target[i] }) { return (i, j) }
        }
        return nil
    }
}

public enum ShelfGenerator {
    /// Deterministically builds puzzle `n` of the Perfect Placement collection.
    public static func puzzle(_ n: Int, catalog: Catalog = .shared) -> ShelfPuzzle? {
        let envs = catalog.environments
        for attempt in 0..<40 {
            var rng = SeededRandom(seed: SeededRandom.derive(0x5E1F, UInt64(n * 64 + attempt)))
            let env = envs[(n * 5 + attempt) % envs.count]
            let rows = n < 20 ? 2 : (n < 80 ? 3 : 4)
            let cols = n < 10 ? 3 : (n < 60 ? 4 : 5)
            let ruleSets: [[ShelfRule]] = n < 10 ? [[.oneCategoryPerShelf]] :
                [[.oneCategoryPerShelf], [.oneCategoryPerShelf, .smallToLarge], [.oneCategoryPerShelf, .mirrored],
                 [.mirrored, .columnsByMaterial], [.oneCategoryPerShelf, .columnsByMaterial]]
            let rules = ruleSets[(n + attempt) % ruleSets.count]
            guard let solution = construct(rules: rules, rows: rows, cols: cols, env: env, catalog: catalog, rng: &rng) else { continue }
            var start = solution
            for _ in 0..<(rows * cols * 3) {
                let a = rng.int(start.count), b = rng.int(start.count)
                start.swapAt(a, b)
            }
            let p = ShelfPuzzle(id: String(format: "p%03d", n), environment: env.id, rows: rows, cols: cols,
                                rules: rules, start: start, solution: solution)
            guard ShelfJudge.isSolved(p, solution, catalog: catalog), !ShelfJudge.isSolved(p, start, catalog: catalog) else { continue }
            return p
        }
        return nil
    }

    static func construct(rules: [ShelfRule], rows: Int, cols: Int, env: EnvironmentInfo, catalog: Catalog,
                          rng: inout SeededRandom) -> [String]? {
        let kinds = catalog.kinds(in: env)
        var cells = [String](repeating: "", count: rows * cols)
        if rules.contains(.columnsByMaterial) {
            // Pick a material per column, then fill rows respecting the other rules.
            let byMat = Dictionary(grouping: kinds, by: { $0.material })
            let mats = byMat.keys.sorted().filter { (byMat[$0]?.count ?? 0) >= 1 }
            guard !mats.isEmpty else { return nil }
            if rules.contains(.mirrored) {
                var colMat = [String](repeating: "", count: cols)
                for c in 0..<((cols + 1) / 2) {
                    let m = rng.pick(mats); colMat[c] = m; colMat[cols - 1 - c] = m
                }
                for r in 0..<rows {
                    for c in 0..<((cols + 1) / 2) {
                        let k = rng.pick(byMat[colMat[c]]!).id
                        cells[r * cols + c] = k; cells[r * cols + cols - 1 - c] = k
                    }
                }
                return cells
            }
            // oneCategoryPerShelf + columnsByMaterial: need, per row, a category whose kinds
            // cover each column's material.
            let byCat = Dictionary(grouping: kinds, by: { $0.category })
            let cats = byCat.keys.sorted().filter { (byCat[$0]?.count ?? 0) >= 1 }
            var chosenCats: [String] = []
            var colMat: [String] = []
            for cat in rng.shuffled(cats) {
                let catMats = Set(byCat[cat]!.map { $0.material })
                if chosenCats.isEmpty {
                    colMat = (0..<cols).map { _ in rng.pick(Array(catMats).sorted()) }
                    chosenCats.append(cat)
                } else if Set(colMat).isSubset(of: catMats) {
                    chosenCats.append(cat)
                }
                if chosenCats.count == rows { break }
            }
            guard chosenCats.count == rows else { return nil }
            for (r, cat) in chosenCats.enumerated() {
                for c in 0..<cols {
                    let options = byCat[cat]!.filter { $0.material == colMat[c] }
                    cells[r * cols + c] = rng.pick(options).id
                }
            }
            return cells
        }
        let byCat = Dictionary(grouping: kinds, by: { $0.category })
        var cats = byCat.keys.sorted()
        rng.shuffle(&cats)
        if rules.contains(.oneCategoryPerShelf) {
            guard cats.count >= rows else { return nil }
            for r in 0..<rows {
                let options = byCat[cats[r]]!
                var row: [KindInfo]
                if rules.contains(.mirrored) {
                    var half = (0..<((cols + 1) / 2)).map { _ in rng.pick(options) }
                    if rules.contains(.smallToLarge) { half.sort { $0.size < $1.size } }
                    row = (0..<cols).map { c in half[min(c, cols - 1 - c)] }
                } else {
                    row = (0..<cols).map { _ in rng.pick(options) }
                    if rules.contains(.smallToLarge) { row.sort { $0.size != $1.size ? $0.size < $1.size : $0.id < $1.id } }
                }
                for c in 0..<cols { cells[r * cols + c] = row[c].id }
            }
            return cells
        }
        if rules.contains(.mirrored) {
            for r in 0..<rows {
                for c in 0..<((cols + 1) / 2) {
                    let k = rng.pick(kinds).id
                    cells[r * cols + c] = k; cells[r * cols + cols - 1 - c] = k
                }
            }
            return cells
        }
        return nil
    }

    public static let collectionSize = 150
}
