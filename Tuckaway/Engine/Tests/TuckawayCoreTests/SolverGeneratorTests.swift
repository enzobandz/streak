import XCTest
@testable import TuckawayCore

final class SolverTests: XCTestCase {
    func testSolvesAndReplays() {
        let r = Rules(Fixture.simple())
        let result = Solver(rules: r).solve()
        XCTAssertTrue(result.solved)
        XCTAssertEqual(Solver.replay(result.moves, rules: r)?.outcome, .won)
    }

    /// Mugs are buried under six other items but only three fit in the tray and only the mug
    /// container is open: provably impossible.
    static func impossible() -> Level {
        var pieces = ["mug", "mug", "mug", "apple", "apple", "apple", "plate", "plate", "plate"].enumerated().map { Fixture.piece($1, $0) }
        for m in 0..<3 { pieces[m].blockers = [3, 4, 5, 6, 7, 8] }
        return Fixture.level(pieces, [(.kind("mug"), 3), (.kind("apple"), 3), (.kind("plate"), 3)], slots: 1, tray: 3)
    }

    func testProvesImpossibleLevelUnsolvable() {
        let result = Solver(rules: Rules(Self.impossible())).solve()
        XCTAssertFalse(result.solved)
        XCTAssertFalse(result.budgetExhausted, "search space fully explored")
    }

    func testValidatorRejectsImpossibleLevel() {
        let report = LevelValidator().validate(Self.impossible())
        XCTAssertFalse(report.isValid)
        XCTAssertTrue(report.errors.contains("unsolvable"))
    }

    func testSameLevelWithBiggerTrayIsSolvable() {
        var l = Self.impossible()
        l.trayCapacity = 6
        XCTAssertTrue(Solver(rules: Rules(l)).solve().solved)
    }

    func testHintIsAlwaysOnAWinningLine() throws {
        let gen = try LevelGenerator().generate(CampaignPlanner.classic(25).spec, seed: 99, id: "h")
        let r = try Rules(level: gen.level)
        var s = r.initialState()
        let solver = Solver(rules: r, budget: 30_000)
        var steps = 0
        while s.outcome == .playing && steps < 200 {
            guard let hint = solver.hint(from: s) else { return XCTFail("no hint from a winnable position") }
            try r.apply(hint, to: &s)
            steps += 1
        }
        XCTAssertEqual(s.outcome, .won, "following hints always wins")
    }
}

final class GeneratorTests: XCTestCase {
    func testGenerationIsDeterministic() throws {
        let plan = CampaignPlanner.classic(137)
        let a = try TunedBuilder().build(plan).level
        let b = try TunedBuilder().build(plan).level
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.fingerprint, b.fingerprint)
    }

    /// Pins generator output so any platform/compiler difference in generation is caught
    /// (run on iOS too: the value must match the Linux build machine).
    func testCrossPlatformGoldenFingerprint() throws {
        let level = LevelGenerator().build(CampaignPlanner.classic(321).spec, seed: 0xC0FFEE, id: "golden")!
        XCTAssertEqual(String(level.fingerprint, radix: 16), GoldenValues.fingerprint321)
    }

    func testGeneratedLevelsAreStructurallySound() throws {
        for n in stride(from: 1, through: 400, by: 13) {
            let level = try TunedBuilder().build(CampaignPlanner.classic(n)).level
            let report = LevelValidator().validate(level, measure: false)
            XCTAssertTrue(report.isValid, "\(level.id): \(report.errors)")
            XCTAssertEqual(level.totalCapacity, level.pieces.count)
            if let m = level.introduces { XCTAssertTrue(level.uses(m), "\(level.id) must use \(m)") }
        }
    }

    func testRandomConfigurationsNeverBreakEngineInvariants() {
        // A lighter version of `tuckaway-tool stress` (100,000 configs) that runs in CI.
        let envs = Catalog.shared.environments
        var accepted = 0
        for i in 0..<400 {
            var rng = SeededRandom(seed: UInt64(i) &* 7919)
            var spec = GenerationSpec(environment: envs[rng.int(envs.count)].id, containerCount: rng.int(in: 3...14))
            spec.trayCapacity = rng.int(in: 3...8); spec.activeSlots = rng.int(in: 1...4)
            spec.burial = rng.int(101); spec.density = rng.int(101); spec.compartments = rng.int(4)
            spec.categoryContainers = rng.int(2); spec.materialContainers = rng.int(2); spec.setContainers = rng.int(2)
            spec.grimePercent = rng.int(40); spec.stains = rng.int(4); spec.capacityVariety = rng.chance(50)
            guard let level = LevelGenerator().build(spec, seed: rng.next(), id: "r\(i)") else { continue }
            let report = LevelValidator(solverBudget: 20_000).validate(level, measure: false)
            let rules = try! Rules(level: level)
            if report.isValid {
                accepted += 1
                XCTAssertEqual(Solver.replay(report.solution!, rules: rules)?.outcome, .won)
            }
            // Random legal play must always terminate in a win or a declared loss.
            var s = rules.initialState()
            var guardSteps = 0
            while s.outcome == .playing {
                let moves = rules.safeMoves(in: s)
                XCTAssertFalse(moves.isEmpty, "engine failed to declare a loss")
                if moves.isEmpty { break }
                try! rules.apply(rng.pick(moves), to: &s)
                XCTAssertLessThanOrEqual(s.tray.count, rules.capacity(s))
                guardSteps += 1
                XCTAssertLessThan(guardSteps, 1000)
            }
        }
        XCTAssertGreaterThan(accepted, 100)
    }
}

final class ValidatorTests: XCTestCase {
    func testRejectsUnbalancedCounts() {
        var l = Fixture.simple()
        l.pieces.removeLast()
        XCTAssertTrue(LevelValidator().validate(l).errors.contains { $0.contains("capacity") })
    }

    func testRejectsCycles() {
        var l = Fixture.simple()
        l.pieces[0].blockers = [1]
        l.pieces[1].blockers = [0]
        let errors = LevelValidator().validate(l).errors
        XCTAssertTrue(errors.contains { $0.contains("circular") })
    }

    func testRejectsUnknownKindAndBadMaterialBin() {
        var l = Fixture.simple()
        l.pieces[0].kind = "unicorn"
        XCTAssertTrue(LevelValidator().validate(l).errors.contains { $0.contains("unknown kind") })
        var m = Fixture.simple()
        m.containers[0].rule = .material("food")
        XCTAssertTrue(LevelValidator().validate(m).errors.contains { $0.contains("not binnable") })
    }

    func testRejectsTinyTrayAndStackedPieces() {
        XCTAssertTrue(LevelValidator().validate(Fixture.simple(tray: 2)).errors.contains { $0.contains("tray capacity") })
        var l = Fixture.simple()
        l.pieces[1].x = l.pieces[0].x; l.pieces[1].y = l.pieces[0].y
        XCTAssertTrue(LevelValidator().validate(l).errors.contains { $0.contains("same spot") })
    }

    func testRejectsImpossibleAssignment() {
        // Three plates for a mug container: counts balance but nothing fits.
        let pieces = ["plate", "plate", "plate"].enumerated().map { Fixture.piece($1, $0) }
        let l = Fixture.level(pieces, [(.kind("mug"), 3)], slots: 1, tray: 3)
        XCTAssertTrue(LevelValidator().validate(l).errors.contains { $0.contains("assignment") })
    }
}

enum GoldenValues {
    /// Recorded on the Linux build machine (Swift 6.1). See testCrossPlatformGoldenFingerprint.
    static let fingerprint321 = "GOLDEN_PLACEHOLDER"
}
