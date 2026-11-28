import XCTest
@testable import TuckawayCore

final class ProgressionTests: XCTestCase {
    func result(won: Bool = true, peak: Int = 1, tray: Int = 6, hints: Int = 0, boosters: Int = 0,
                ref: LevelRef = .pack(.classic, index: 0), collected: [String: Int] = ["mug": 3]) -> LevelResult {
        LevelResult(ref: ref, won: won, moves: 10, seconds: 60, peakTray: peak, trayCapacity: tray,
                    hintsUsed: hints, boostersUsed: boosters, tier: .easy, collected: collected, environment: "luxury_kitchen")
    }

    func testStarsAreTransparent() {
        XCTAssertEqual(result(peak: 3, tray: 6).stars, 3)
        XCTAssertEqual(result(peak: 4, tray: 6).stars, 2)
        XCTAssertEqual(result(peak: 1, hints: 1).stars, 2)
        XCTAssertEqual(result(peak: 6, boosters: 1).stars, 1)
        XCTAssertEqual(result(won: false).stars, 0)
    }

    func testFirstWinRewardsAndReplayOnlyRewardsImprovement() {
        var p = PlayerProfile()
        let coins0 = p.coins
        let first = p.record(result(peak: 5, tray: 6), day: 300)
        XCTAssertEqual(first.stars, 2)
        XCTAssertGreaterThan(first.coins, 0)
        XCTAssertEqual(p.classicCleared, 1)
        XCTAssertEqual(first.newDiscoveries, ["mug"])
        XCTAssertTrue(first.newAchievements.contains("first_tuck"))
        let replaySame = p.record(result(peak: 5, tray: 6), day: 300)
        let improved = p.record(result(peak: 1, tray: 6), day: 300)
        XCTAssertLessThan(replaySame.coins, first.coins)
        XCTAssertEqual(p.stars["classic:0"], 3)
        XCTAssertGreaterThanOrEqual(improved.coins, 5)
        XCTAssertEqual(p.coins, coins0 + first.coins + replaySame.coins + improved.coins)
    }

    func testLevelCurve() {
        XCTAssertEqual(PlayerProfile.level(forXP: 0).level, 1)
        XCTAssertEqual(PlayerProfile.level(forXP: 119).level, 1)
        XCTAssertEqual(PlayerProfile.level(forXP: 120).level, 2)
        XCTAssertEqual(PlayerProfile.level(forXP: 120 + 150).level, 3)
    }

    func testMissionsAreDeterministicAndProgress() {
        XCTAssertEqual(MissionBoard.missions(for: 42).map { $0.goal }, MissionBoard.missions(for: 42).map { $0.goal })
        var board = MissionBoard()
        board.ensure(day: 42)
        XCTAssertEqual(board.missions.count, 3)
        var p = PlayerProfile()
        for i in 0..<10 { _ = p.record(result(peak: 0, ref: .pack(.classic, index: i)), day: 42) }
        XCTAssertTrue(p.missions.missions.contains { $0.done }, "ten perfect, tray-free wins complete at least one mission")
    }

    func testStreakToleratesOneRestDayPerWeek() {
        var s = Streak()
        s.record(day: 70); s.record(day: 71)
        XCTAssertEqual(s.current, 2)
        s.record(day: 73) // skipped 72: rest day
        XCTAssertEqual(s.current, 3)
        s.record(day: 75) // second skip in the same week resets
        XCTAssertEqual(s.current, 1)
        XCTAssertEqual(s.best, 3)
    }

    func testEconomySpending() {
        var p = PlayerProfile()
        p.coins = 100
        XCTAssertTrue(p.buyBooster(.extraSlot))
        XCTAssertEqual(p.coins, 10)
        XCTAssertFalse(p.buyHint(), "can't overspend")
        XCTAssertEqual(p.coins, 10)
        p.hints = 0
        p.refillFreeHints(day: 5)
        XCTAssertEqual(p.hints, 3)
        p.hints = 1
        p.refillFreeHints(day: 5)
        XCTAssertEqual(p.hints, 1, "only once per day")
    }

    func testSeasonsWrapAroundNewYear() {
        let winter = Season.all[0]
        XCTAssertTrue(winter.contains(month: 12, day: 24))
        XCTAssertTrue(winter.contains(month: 1, day: 3))
        XCTAssertFalse(winter.contains(month: 2, day: 1))
    }

    func testAchievementIDsAreUniqueAndGameCenterReady() {
        let ids = Achievements.all.map { $0.id }
        XCTAssertEqual(Set(ids).count, ids.count)
        XCTAssertTrue(Achievements.all.allSatisfy { $0.gameCenterID.hasPrefix("tuckaway.ach.") })
    }
}

final class SaveTests: XCTestCase {
    var dir: URL!
    override func setUp() {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent("tuckaway-\(UUID().uuidString)")
    }
    override func tearDown() { try? FileManager.default.removeItem(at: dir) }

    func testRoundTripAndBackupRecovery() throws {
        let store = SaveStore(directory: dir)
        XCTAssertEqual(store.load().1, .fresh)
        var f = SaveFile()
        f.profile.coins = 777
        try store.save(f)
        f.profile.coins = 888
        try store.save(f)
        XCTAssertEqual(store.load().0.profile.coins, 888)
        // Corrupt the main file: the backup (previous good save) is used.
        try Data("{not json".utf8).write(to: dir.appendingPathComponent("save.json"))
        let (loaded, source) = store.load()
        XCTAssertEqual(source, .backup)
        XCTAssertEqual(loaded.profile.coins, 777)
    }

    func testChecksumDetectsTampering() throws {
        var data = try SaveStore.encode(SaveFile())
        if let i = data.firstIndex(of: UInt8(ascii: "7")) { data[i] = UInt8(ascii: "8") } // flip a digit somewhere
        else { data.append(contentsOf: Array(" ".utf8)) }
        XCTAssertThrowsError(try SaveStore.decode(data.prefix(data.count - 3) + Data("}}}".utf8)))
    }

    func testProfileEncodesAllCollections() throws {
        var f = SaveFile()
        f.profile.boosters[.magnet] = 7
        f.profile.dailyResults[12] = 40
        f.profile.decor.placements["cozy_bedroom"] = ["rug": "cottage"]
        let data = try SaveStore.encode(f)
        XCTAssertEqual(try SaveStore.decode(data), f)
    }
}

final class CommerceTests: XCTestCase {
    func testLifetimeIncludesEverything() {
        let e = EntitlementSet(verifiedProductIDs: [ProductID.lifetime])
        XCTAssertTrue(e.adFree)
        XCTAssertTrue(e.hasPack(.grandTour))
        XCTAssertTrue(e.owns(ProductID.decorRoyal))
    }

    func testConsumablesNeverBecomeEntitlements() {
        let e = EntitlementSet(verifiedProductIDs: [ProductID.coinsLarge])
        XCTAssertTrue(e.owned.isEmpty)
        XCTAssertFalse(e.hasPack(.grandTour))
        XCTAssertTrue(e.hasPack(.classic))
    }

    func ctx(_ mutate: (inout AdPolicy.Context) -> Void = { _ in }) -> AdPolicy.Context {
        var c = AdPolicy.Context(entitlements: EntitlementSet(), online: true, consentAllowsAds: true, mode: .classic,
                                 wonLastLevel: true, inPuzzle: false, classicCleared: 40, levelsSinceLastAd: 5,
                                 secondsSinceLastAd: 1000, shownThisSession: 0, shownToday: 0)
        mutate(&c)
        return c
    }

    func testInterstitialPolicy() {
        let p = AdPolicy()
        XCTAssertEqual(p.interstitial(ctx()), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.entitlements = EntitlementSet(verifiedProductIDs: [ProductID.removeAds]) }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.inPuzzle = true }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.online = false }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.consentAllowsAds = false }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.mode = .zen }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.mode = .daily }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.wonLastLevel = false }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.classicCleared = 3 }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.levelsSinceLastAd = 1 }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.secondsSinceLastAd = 30 }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.shownThisSession = 3 }), .show)
        XCTAssertNotEqual(p.interstitial(ctx { $0.shownToday = 8 }), .show)
        XCTAssertFalse(p.rewardedAvailable(online: false, consentAllowsAds: true, shownToday: 0))
        XCTAssertTrue(p.rewardedAvailable(online: true, consentAllowsAds: true, shownToday: 0))
    }
}

final class MakeoverTests: XCTestCase {
    func testDecoratingRequiresRestoredRoomAndOwnedStyle() throws {
        var p = PlayerProfile()
        let none = EntitlementSet()
        XCTAssertThrowsError(try p.place(style: "classic", spot: .rug, in: "cozy_bedroom", entitlements: none)) {
            XCTAssertEqual($0 as? MakeoverError, .roomNotRestored)
        }
        p.progress["classic"] = 10
        try p.place(style: "classic", spot: .rug, in: "cozy_bedroom", entitlements: none)
        XCTAssertThrowsError(try p.place(style: "cottage", spot: .rug, in: "cozy_bedroom", entitlements: none)) {
            XCTAssertEqual($0 as? MakeoverError, .styleLocked)
        }
        p.coins = 500
        try p.unlockStyle("cottage")
        XCTAssertEqual(p.coins, 380)
        try p.place(style: "cottage", spot: .lamp, in: "cozy_bedroom", entitlements: none)
        XCTAssertThrowsError(try p.place(style: "royal", spot: .lamp, in: "cozy_bedroom", entitlements: none))
        try p.place(style: "royal", spot: .lamp, in: "cozy_bedroom", entitlements: EntitlementSet(verifiedProductIDs: [ProductID.decorRoyal]))
        for spot in DecorSpot.allCases { try p.place(style: "classic", spot: spot, in: "cozy_bedroom", entitlements: none) }
        XCTAssertEqual(p.stats.roomsDecorated, 1)
        XCTAssertNotNil(p.achievements["decorate_first"])
    }

    func testSeasonalStylesOnlySellInSeason() {
        var p = PlayerProfile()
        p.coins = 1000
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
        let july = cal.date(from: DateComponents(year: 2027, month: 7, day: 4))!
        XCTAssertThrowsError(try p.unlockStyle("festive", now: july, calendar: cal))
        XCTAssertNoThrow(try p.unlockStyle("coastal", now: july, calendar: cal))
    }
}

final class AnalyticsTests: XCTestCase {
    func testRetentionAndOptOut() {
        let a = Analytics()
        a.log(.sessionStart(day: 100))
        a.log(.sessionStart(day: 101))
        a.log(.sessionStart(day: 108))
        XCTAssertEqual(a.local.retained(day: 1), true)
        XCTAssertEqual(a.local.retained(day: 7), false)
        XCTAssertNil(a.local.retained(day: 30), "not yet knowable")
        a.enabled = false
        a.log(.storeViewed)
        XCTAssertEqual(a.local.storeViews, 0)
    }

    func testFrustratingLevelsAndParametersHaveNoPersonalData() {
        var l = LocalAnalytics()
        for _ in 0..<6 { l.record(.levelStart(ref: "classic:9", mode: .classic)); l.record(.levelEnd(ref: "classic:9", mode: .classic, won: false, reason: .noRoom, seconds: 50, moves: 20, hints: 0, undos: 0)) }
        XCTAssertEqual(l.frustratingLevels(), ["classic:9"])
        let allKeys = Set(AnalyticsEvent.levelEnd(ref: "x", mode: .classic, won: true, reason: nil, seconds: 1, moves: 1, hints: 0, undos: 0).parameters.keys)
        XCTAssertTrue(allKeys.isDisjoint(with: ["name", "email", "idfa", "location"]))
    }
}

final class PlacementTests: XCTestCase {
    func testWholeCollectionIsSolvableAndStartsUnsolved() {
        for n in 1...ShelfGenerator.collectionSize {
            guard let p = ShelfGenerator.puzzle(n) else { return XCTFail("puzzle \(n) failed to generate") }
            XCTAssertTrue(ShelfJudge.isSolved(p, p.solution), p.id)
            XCTAssertFalse(ShelfJudge.isSolved(p, p.start), p.id)
            XCTAssertEqual(p.start.sorted(), p.solution.sorted(), "same items, different order")
        }
    }

    func testHintsConverge() {
        let p = ShelfGenerator.puzzle(77)!
        var cells = p.start
        var swaps = 0
        while let (a, b) = ShelfJudge.hint(p, cells), swaps < 100 { cells.swapAt(a, b); swaps += 1 }
        XCTAssertTrue(ShelfJudge.isSolved(p, cells))
        XCTAssertLessThan(swaps, p.rows * p.cols)
    }

    func testDeterministic() {
        XCTAssertEqual(ShelfGenerator.puzzle(33), ShelfGenerator.puzzle(33))
    }
}

final class ModesTests: XCTestCase {
    func testDailyIsSameForEveryoneAndChangesDaily() {
        let a = ProceduralLevels.dailyPlan(day: 330), b = ProceduralLevels.dailyPlan(day: 330), c = ProceduralLevels.dailyPlan(day: 331)
        XCTAssertEqual(a.seed, b.seed)
        XCTAssertNotEqual(a.seed, c.seed)
        let l1 = ProceduralLevels.make(a), l2 = ProceduralLevels.make(b)
        XCTAssertNotNil(l1)
        XCTAssertEqual(l1, l2)
    }

    func testDayNumberIsUTC() {
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
        XCTAssertEqual(ProceduralLevels.dayNumber(for: cal.date(from: DateComponents(year: 2026, month: 1, day: 1, hour: 23))!), 0)
        XCTAssertEqual(ProceduralLevels.dayNumber(for: cal.date(from: DateComponents(year: 2026, month: 2, day: 1))!), 31)
    }

    func testZenNeverLoses() throws {
        let level = try XCTUnwrap(ProceduralLevels.make(ProceduralLevels.zenPlan(seed: 5)))
        let r = try Rules(level: level)
        var s = r.initialState()
        var rng = SeededRandom(seed: 1)
        while s.outcome == .playing {
            let moves = r.safeMoves(in: s)
            try r.apply(rng.pick(moves), to: &s)
        }
        XCTAssertEqual(s.outcome, .won, "with an unlimited tray every order of play wins")
    }

    func testEndlessAndSpeedProduceVerifiedLevels() {
        for i in 0..<5 { XCTAssertNotNil(ProceduralLevels.make(ProceduralLevels.endlessPlan(run: 77, index: i * 6))) }
        let speed = ProceduralLevels.make(ProceduralLevels.speedPlan(seed: 3))
        XCTAssertNotNil(speed)
        XCTAssertGreaterThan(ProceduralLevels.speedTimeLimit(for: speed!), 20)
    }

    func testModeRulesMatchPromises() {
        XCTAssertFalse(GameMode.zen.rules.canLose)
        XCTAssertFalse(GameMode.zen.rules.interstitialEligible)
        XCTAssertTrue(GameMode.speed.rules.timed)
        XCTAssertEqual(GameMode.expert.rules.undoLimit, 3)
        XCTAssertNil(GameMode.classic.rules.undoLimit, "undo is free and unlimited in Classic")
        XCTAssertFalse(GameMode.daily.rules.boostersAllowed, "daily rankings stay fair")
    }
}

/// GameSession is @MainActor. Test bodies hop to the main actor explicitly (a class-level
/// @MainActor annotation trips a Linux XCTest discovery bug).
final class SessionTests: XCTestCase {
    func testTapUndoRestart() async throws {
        try await MainActor.run {
            let s = try GameSession(ref: .pack(.classic, index: 0), level: Fixture.simple())
            guard case .applied = s.tap(piece: 3) else { return XCTFail() }
            XCTAssertEqual(s.state.tray, [3])
            XCTAssertTrue(s.undo())
            XCTAssertTrue(s.state.tray.isEmpty)
            XCTAssertEqual(s.undosUsed, 1)
            s.tap(piece: 0); s.restart()
            XCTAssertEqual(s.state, s.rules.initialState())
        }
    }

    func testShieldRefusesOverflowAndContinueWorks() async throws {
        try await MainActor.run {
            var pieces = ["mug", "mug", "mug", "plate", "plate", "plate", "apple", "apple", "apple"].enumerated().map { Fixture.piece($1, $0) }
            for m in 0..<3 { pieces[m].blockers = [6] }
            let l = Fixture.level(pieces, [(.kind("mug"), 3), (.kind("plate"), 3), (.kind("apple"), 3)], slots: 1, tray: 3)
            let s = try GameSession(ref: .pack(.classic, index: 0), level: l, shield: true)
            s.tap(piece: 3); s.tap(piece: 4)
            s.tap(piece: 5)
            XCTAssertEqual(s.outcome, .lost(.noRoom))
            XCTAssertTrue(s.continueWithExtraSlot())
            XCTAssertEqual(s.outcome, .playing)
            XCTAssertEqual(s.trayCapacity, 4)
            XCTAssertEqual(s.boostersUsed, 1)
        }
    }

    func testHintAndHonestUndoAdvice() async throws {
        let s = try await MainActor.run { try GameSession(ref: .pack(.classic, index: 0), level: Fixture.simple()) }
        let h = await s.requestHint()
        guard case .move = h else { return XCTFail("expected a move hint, got \(h)") }
        let used = await MainActor.run { s.hintsUsed }
        XCTAssertEqual(used, 1)

        var pieces = ["mug", "mug", "mug", "plate", "plate", "plate", "apple", "apple", "apple"].enumerated().map { Fixture.piece($1, $0) }
        pieces[0].blockers = [6, 7, 8]
        let l = Fixture.level(pieces, [(.kind("mug"), 3), (.kind("apple"), 3), (.kind("plate"), 3)], slots: 1, tray: 3)
        let t = try await MainActor.run { () throws -> GameSession in
            let t = try GameSession(ref: .pack(.classic, index: 1), level: l, shield: true)
            t.tap(piece: 3); t.tap(piece: 4) // two plates parked: now the three apples can't all fit
            return t
        }
        let advice = await t.requestHint()
        // After one undo the tray would still need room for a plate plus three apples (4 > 3);
        // two undos empty it, so the honest answer is 2.
        XCTAssertEqual(advice, .undo(2))
    }

    func testSaveRestoreReproducesState() async throws {
        let gen = try LevelGenerator().generate(CampaignPlanner.classic(44).spec, seed: 4, id: "r")
        try await MainActor.run {
            let s = try GameSession(ref: .pack(.classic, index: 43), level: gen.level)
            for m in gen.level.solution!.prefix(9) { s.perform(m) }
            let saved = s.savedRun()
            let data = try JSONEncoder().encode(saved)
            let restored = GameSession.restore(try JSONDecoder().decode(SavedRun.self, from: data), level: gen.level, shield: true)
            XCTAssertEqual(restored?.state, s.state)
        }
    }

    func testSpeedTimer() async throws {
        let level = try XCTUnwrap(ProceduralLevels.make(ProceduralLevels.speedPlan(seed: 8)))
        try await MainActor.run {
            let s = try GameSession(ref: .speed(seed: 8), level: level)
            XCTAssertNotNil(s.timeLimit)
            s.tick(seconds: s.timeLimit! + 1)
            XCTAssertEqual(s.outcome, .lost(.timeUp))
        }
    }

    func testResultCountsCollectedObjects() async throws {
        try await MainActor.run {
            let s = try GameSession(ref: .pack(.classic, index: 0), level: Fixture.simple())
            for p in [0, 1, 2, 3, 4, 5] { s.tap(piece: p) }
            let r = s.result()
            XCTAssertTrue(r.won)
            XCTAssertEqual(r.collected, ["mug": 3, "plate": 3])
        }
    }
}

final class SaveCompatibilityTests: XCTestCase {
    /// A save from an older version (missing newer fields) must still load with defaults.
    func testOldSavesMissingFieldsStillDecode() throws {
        let json = #"{"version":1,"profile":{"coins":42,"xp":10},"settings":{"musicVolume":0.1}}"#
        let f = try JSONDecoder().decode(SaveFile.self, from: Data(json.utf8))
        XCTAssertEqual(f.profile.coins, 42)
        XCTAssertEqual(f.profile.hints, PlayerProfile().hints)
        XCTAssertEqual(f.settings.musicVolume, 0.1)
        XCTAssertEqual(f.settings.mistakeShield, true)
        XCTAssertTrue(f.processedTransactions.isEmpty)
    }

    func testEmptyObjectDecodesToDefaults() throws {
        let f = try JSONDecoder().decode(SaveFile.self, from: Data("{}".utf8))
        XCTAssertEqual(f.profile, PlayerProfile())
        XCTAssertEqual(f.settings, Settings())
    }
}
