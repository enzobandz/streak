import Foundation
import TuckawayCore

// tuckaway-tool: offline content pipeline.
//
//   tuckaway-tool campaign [out.json] [--limit N]   generate + validate every shipped pack
//   tuckaway-tool verify   levels.json              independently re-validate a level file
//   tuckaway-tool stress   N [--threads T]          generate/solve N random configurations
//   tuckaway-tool report   levels.json out.md       difficulty/validation report (markdown)
//   tuckaway-tool daily    FIRST_DAY COUNT          check Daily puzzles for a range of days

setvbuf(stdout, nil, _IOLBF, 0)
let args = CommandLine.arguments
func flag(_ name: String) -> String? {
    guard let i = args.firstIndex(of: name), i + 1 < args.count else { return nil }
    return args[i + 1]
}
func die(_ msg: String) -> Never { FileHandle.standardError.write((msg + "\n").data(using: .utf8)!); exit(1) }

final class ResultBox<T>: @unchecked Sendable {
    var items: [T?]
    let lock = NSLock()
    init(_ n: Int) { items = .init(repeating: nil, count: n) }
}
final class WorkCounter: @unchecked Sendable {
    private var value = 0
    private let lock = NSLock()
    init() {}
    func take() -> Int { lock.lock(); defer { lock.unlock() }; let v = value; value += 1; return v }
}

/// Simple parallel map over indices (results kept in index order => deterministic output).
func parallelMap<T: Sendable>(_ count: Int, threads: Int, _ body: @escaping @Sendable (Int) -> T) -> [T] {
    let box = ResultBox<T>(count)
    let counter = WorkCounter()
    let group = DispatchGroup()
    for _ in 0..<max(1, threads) {
        group.enter()
        Thread.detachNewThread {
            while true {
                let i = counter.take()
                if i >= count { break }
                let r = body(i)
                box.lock.lock(); box.items[i] = r; box.lock.unlock()
            }
            group.leave()
        }
    }
    group.wait()
    return box.items.map { $0! }
}

let threads = Int(flag("--threads") ?? "") ?? ProcessInfo.processInfo.activeProcessorCount

switch args.count > 1 ? args[1] : "" {
case "campaign":
    let out = args.count > 2 && !args[2].hasPrefix("--") ? args[2] : "levels.json"
    let limit = Int(flag("--limit") ?? "")
    var packs: [String: [Level]] = [:]
    let t0 = Date()
    for pack in PackID.allCases {
        let n = min(pack.levelCount, limit ?? pack.levelCount)
        struct Built: Sendable { let level: Level?; let rounds: Int; let widened: Int; let error: String? }
        let results = parallelMap(n, threads: threads) { i -> Built in
            let plan = CampaignPlanner.plan(pack, i + 1)
            do {
                let o = try TunedBuilder().build(plan)
                return Built(level: o.level, rounds: o.rounds, widened: o.widened, error: nil)
            } catch { return Built(level: nil, rounds: 0, widened: 0, error: "\(plan.id): \(error)") }
        }
        let failures = results.compactMap { $0.error }
        if !failures.isEmpty { die("pack \(pack.rawValue) failed:\n" + failures.joined(separator: "\n")) }
        var levels = results.map { $0.level! }
        // Duplicate detection across the pack.
        var seen = Set<UInt64>()
        for l in levels where !seen.insert(l.fingerprint).inserted { die("duplicate level \(l.id) in \(pack.rawValue)") }
        levels.sort { $0.id < $1.id }
        packs[pack.rawValue] = levels
        let widened = results.filter { $0.widened > 0 }.count
        let tiers = Dictionary(grouping: levels, by: { $0.metrics!.tier.key }).mapValues { $0.count }
        print("pack \(pack.rawValue): \(levels.count) levels, widened \(widened), tiers \(tiers.sorted { $0.key < $1.key })")
    }
    let lib = LevelLibrary(packs: packs)
    try! lib.encoded().write(to: URL(fileURLWithPath: out))
    print("wrote \(out) in \(Int(Date().timeIntervalSince(t0)))s")

case "verify":
    guard args.count > 2, let data = FileManager.default.contents(atPath: args[2]) else { die("usage: verify levels.json") }
    let lib = try! LevelLibrary.load(from: data)
    var total = 0
    var failures: [String] = []
    for pack in PackID.allCases {
        let levels = lib.levels(pack)
        if levels.count != pack.levelCount { failures.append("\(pack.rawValue): \(levels.count) levels, expected \(pack.levelCount)") }
        let errs = parallelMap(levels.count, threads: threads) { i -> String? in
            let level = levels[i]
            // Fresh validation, ignoring the stored solution...
            let report = LevelValidator().validate(level, measure: false)
            if !report.isValid { return "\(level.id): \(report.errors.joined(separator: "; "))" }
            // ...and the stored solution must replay to a win on its own.
            guard let sol = level.solution, let rules = try? Rules(level: level),
                  let end = Solver.replay(sol, rules: rules), end.outcome == .won else { return "\(level.id): stored solution invalid" }
            return nil
        }
        failures += errs.compactMap { $0 }
        total += levels.count
    }
    if failures.isEmpty { print("VERIFIED \(total) levels: all solvable, stored solutions replay to a win") }
    else { die("FAILED:\n" + failures.joined(separator: "\n")) }

case "stress":
    let n = Int(args.count > 2 ? args[2] : "") ?? 10_000
    let t0 = Date()
    let envs = Catalog.shared.environments
    struct R: Sendable { let valid: Bool; let rejected: String?; let crashFree: Bool; let nodes: Int; let ms: Double }
    let results = parallelMap(n, threads: threads) { i -> R in
        var rng = SeededRandom(seed: SeededRandom.derive(0x57E55, UInt64(i)))
        var spec = GenerationSpec(environment: envs[rng.int(envs.count)].id, containerCount: rng.int(in: 3...20))
        spec.trayCapacity = rng.int(in: 3...8)
        spec.activeSlots = rng.int(in: 1...4)
        spec.pileCount = rng.int(in: 1...6)
        spec.burial = rng.int(101); spec.density = rng.int(101)
        spec.compartments = rng.int(4); spec.grimePercent = rng.chance(30) ? rng.int(60) : 0
        spec.stains = rng.chance(20) ? rng.int(8) : 0
        spec.categoryContainers = rng.int(3); spec.materialContainers = rng.int(2); spec.setContainers = rng.int(2)
        spec.capacityVariety = rng.chance(50)
        let start = Date()
        var gen = LevelGenerator(); gen.maxAttempts = 1; gen.solverBudget = 30_000
        guard let level = gen.build(spec, seed: rng.next(), id: "s\(i)") else {
            return R(valid: false, rejected: "layout", crashFree: true, nodes: 0, ms: 0)
        }
        let report = LevelValidator(solverBudget: 30_000).validate(level, measure: false)
        var ok = true
        if report.isValid {
            // Independent check: replay and confirm win; random play never corrupts state.
            let rules = try! Rules(level: level)
            if Solver.replay(report.solution!, rules: rules)?.outcome != .won { ok = false }
            var s = rules.initialState()
            var r2 = SeededRandom(seed: UInt64(i))
            while s.outcome == .playing {
                let moves = rules.safeMoves(in: s)
                if moves.isEmpty { ok = false; break } // engine must have declared a loss
                try! rules.apply(r2.pick(moves), to: &s)
                if s.tray.count > rules.trayCapacity { ok = false; break }
            }
        }
        return R(valid: report.isValid, rejected: report.isValid ? nil : report.errors.first, crashFree: ok,
                 nodes: 0, ms: Date().timeIntervalSince(start) * 1000)
    }
    let valid = results.filter { $0.valid }.count
    let broken = results.filter { !$0.crashFree }.count
    var reasons: [String: Int] = [:]
    for r in results { if let why = r.rejected { reasons[String(why.prefix(40)), default: 0] += 1 } }
    let times = results.map { $0.ms }.sorted()
    print("stress: \(n) configurations in \(Int(Date().timeIntervalSince(t0)))s")
    print("  accepted (solver-verified): \(valid)   rejected: \(n - valid)   engine invariant violations: \(broken)")
    print("  per-config ms: median \(String(format: "%.1f", times[times.count / 2])) p99 \(String(format: "%.1f", times[times.count * 99 / 100])) max \(String(format: "%.1f", times.last!))")
    for (k, v) in reasons.sorted(by: { $0.value > $1.value }).prefix(8) { print("  rejected: \(v) x \(k)") }
    if broken > 0 { exit(2) }

case "daily":
    let first = Int(args.count > 2 ? args[2] : "") ?? ProceduralLevels.dayNumber(for: Date())
    let count = Int(args.count > 3 ? args[3] : "") ?? 30
    let results = parallelMap(count, threads: threads) { i -> String? in
        let plan = ProceduralLevels.dailyPlan(day: first + i)
        return ProceduralLevels.make(plan) == nil ? plan.id : nil
    }
    let failed = results.compactMap { $0 }
    print("daily: \(count - failed.count)/\(count) days produced a verified puzzle; failed: \(failed)")

case "report":
    guard args.count > 3, let data = FileManager.default.contents(atPath: args[2]) else { die("usage: report levels.json out.md") }
    let lib = try! LevelLibrary.load(from: data)
    var md = "# Level validation report\n\nGenerated by `tuckaway-tool report` from `\(args[2])`.\n\n"
    md += "| Pack | Levels | Relaxed | Easy | Medium | Hard | Expert | Median score | Median casual win % | Median careful win % | Max solver nodes |\n|---|---|---|---|---|---|---|---|---|---|---|\n"
    for pack in PackID.allCases {
        let ls = lib.levels(pack)
        guard !ls.isEmpty else { continue }
        let ms = ls.map { $0.metrics! }
        func count(_ t: DifficultyTier) -> Int { ms.filter { $0.tier == t }.count }
        func median(_ xs: [Int]) -> Int { xs.sorted()[xs.count / 2] }
        md += "| \(pack.rawValue) | \(ls.count) | \(count(.relaxed)) | \(count(.easy)) | \(count(.medium)) | \(count(.hard)) | \(count(.expert)) | \(median(ms.map { $0.score })) | \(median(ms.map { $0.casualWinRate })) | \(median(ms.map { $0.carefulWinRate })) | \(ms.map { $0.solverNodes }.max()!) |\n"
    }
    md += "\n## Classic campaign curve (every 25th level)\n\n| Level | Room | Pieces | Containers | Tray | Slots | Depth | Casual win % | Careful win % | Score | Tier | Introduces |\n|---|---|---|---|---|---|---|---|---|---|---|---|\n"
    for l in lib.levels(.classic) {
        let n = Int(l.id.dropFirst())!
        guard n <= 12 || n % 25 == 0 || l.introduces != nil else { continue }
        let m = l.metrics!
        md += "| \(n) | \(l.environment) | \(m.pieces) | \(m.containers) | \(m.trayCapacity) | \(m.activeSlots) | \(m.maxDepth) | \(m.casualWinRate) | \(m.carefulWinRate) | \(m.score) | \(m.tier.key) | \(l.introduces?.rawValue ?? "") |\n"
    }
    try! md.write(toFile: args[3], atomically: true, encoding: .utf8)
    print("wrote \(args[3])")

case "debug":
    let pack = PackID(rawValue: args[2])!
    let n = Int(args[3])!
    let plan = CampaignPlanner.plan(pack, n)
    print("plan target \(plan.targetScore) spec \(plan.spec)")
    for a in 0..<5 {
        guard let level = LevelGenerator().build(plan.spec, seed: SeededRandom.derive(plan.seed, UInt64(a)), id: plan.id) else { print("layout nil"); continue }
        let r = LevelValidator().validate(level)
        print("attempt \(a): valid \(r.isValid) errors \(r.errors.prefix(3)) score \(r.metrics?.score ?? -1) casual \(r.metrics?.casualWinRate ?? -1) careful \(r.metrics?.carefulWinRate ?? -1)")
    }

default:
    print("usage: tuckaway-tool campaign|verify|stress|daily|report ...")
}
