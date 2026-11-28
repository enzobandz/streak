import XCTest
@testable import TuckawayCore

final class RulesTests: XCTestCase {
    func testInitialStateOpensFirstContainers() {
        let r = Rules(Fixture.simple())
        let s = r.initialState()
        XCTAssertEqual(s.slots.count, 1)
        XCTAssertEqual(s.slots[0]?.spec, 0)
        XCTAssertEqual(s.nextSpec, 1)
        XCTAssertEqual(s.outcome, .playing)
    }

    func testTapPlacesMatchingItemAndParksOthersInTray() throws {
        let r = Rules(Fixture.simple())
        var s = r.initialState()
        let e1 = try r.apply(.collect(piece: 3, target: .auto), to: &s)
        XCTAssertEqual(e1, [.toTray(piece: 3, index: 0)])
        XCTAssertEqual(s.tray, [3])
        let e2 = try r.apply(.collect(piece: 0, target: .auto), to: &s)
        XCTAssertEqual(e2, [.placed(piece: 0, slot: 0)])
        XCTAssertEqual(s.slots[0]?.filled, [0])
    }

    func testCompletionBringsNextContainerAndTrayFlowsIn() throws {
        let r = Rules(Fixture.simple())
        var s = r.initialState()
        try r.apply(.collect(piece: 3, target: .auto), to: &s)
        try r.apply(.collect(piece: 0, target: .auto), to: &s)
        try r.apply(.collect(piece: 1, target: .auto), to: &s)
        let e = try r.apply(.collect(piece: 2, target: .auto), to: &s)
        XCTAssertEqual(e, [.placed(piece: 2, slot: 0), .containerCompleted(slot: 0, spec: 0),
                           .containerArrived(slot: 0, spec: 1), .trayToContainer(piece: 3, fromIndex: 0, slot: 0)])
        XCTAssertTrue(s.tray.isEmpty)
        XCTAssertEqual(s.slots[0]?.filled, [3])
        try r.apply(.collect(piece: 4, target: .auto), to: &s)
        let last = try r.apply(.collect(piece: 5, target: .auto), to: &s)
        XCTAssertEqual(last.last, .won)
        XCTAssertEqual(s.outcome, .won)
        XCTAssertThrowsError(try r.apply(.collect(piece: 5, target: .auto), to: &s)) { XCTAssertEqual($0 as? MoveError, .gameOver) }
    }

    func testLayeringBlocksUntilTopItemIsGone() throws {
        var pieces = Fixture.simple().pieces
        pieces[0].blockers = [5] // plate 5 rests on mug 0
        let l = Fixture.level(pieces, [(.kind("mug"), 3), (.kind("plate"), 3)], slots: 1, tray: 3)
        let r = Rules(l)
        var s = r.initialState()
        XCTAssertFalse(r.isFree(0, in: s))
        XCTAssertThrowsError(try r.apply(.collect(piece: 0, target: .auto), to: &s)) { XCTAssertEqual($0 as? MoveError, .notFree) }
        try r.apply(.collect(piece: 5, target: .auto), to: &s)
        XCTAssertTrue(r.isFree(0, in: s))
    }

    func testTrayOverflowLosesWithoutShieldAndIsRefusedWithShield() throws {
        let kinds = ["mug", "mug", "mug", "plate", "plate", "plate", "apple", "apple", "apple"]
        let pieces = kinds.enumerated().map { Fixture.piece($1, $0) }
        let l = Fixture.level(pieces, [(.kind("mug"), 3), (.kind("plate"), 3), (.kind("apple"), 3)], slots: 1, tray: 3)
        let r = Rules(l)
        var s = r.initialState()
        for p in [3, 4, 5] { try r.apply(.collect(piece: p, target: .auto), to: &s) }
        XCTAssertEqual(s.tray.count, 3)
        XCTAssertEqual(s.outcome, .playing, "mugs still fit, so the level continues")
        XCTAssertTrue(r.wouldOverflow(.collect(piece: 6, target: .auto), in: s))
        var shielded = s
        XCTAssertThrowsError(try r.apply(.collect(piece: 6, target: .auto), to: &shielded, shield: true)) {
            XCTAssertEqual($0 as? MoveError, .shieldRefusedOverflow)
        }
        XCTAssertEqual(shielded, s, "a refused move changes nothing")
        try r.apply(.collect(piece: 6, target: .auto), to: &s)
        XCTAssertEqual(s.outcome, .lost(.trayOverflow))
    }

    func testNoRoomIsDetectedImmediately() throws {
        var pieces = ["mug", "mug", "mug", "plate", "plate", "plate", "apple", "apple", "apple"].enumerated().map { Fixture.piece($1, $0) }
        for m in 0..<3 { pieces[m].blockers = [6] } // every mug lies under apple 6
        let l = Fixture.level(pieces, [(.kind("mug"), 3), (.kind("plate"), 3), (.kind("apple"), 3)], slots: 1, tray: 3)
        let r = Rules(l)
        var s = r.initialState()
        try r.apply(.collect(piece: 3, target: .auto), to: &s)
        try r.apply(.collect(piece: 4, target: .auto), to: &s)
        let e = try r.apply(.collect(piece: 5, target: .auto), to: &s)
        XCTAssertEqual(e.last, .lost(.noRoom))
        XCTAssertFalse(r.hasSafeMove(in: s))
    }

    func testPriorityKindBeatsCategoryAndDragCanChoose() throws {
        let pieces = ["mug", "teacup", "mug", "mug"].enumerated().map { Fixture.piece($1, $0) }
        let l = Fixture.level(pieces, [(.category("drinkware"), 1), (.kind("mug"), 3)], slots: 2, tray: 3)
        let r = Rules(l)
        var s = r.initialState()
        XCTAssertEqual(r.acceptingSlots(for: 0, in: s), [1, 0], "exact-kind container is preferred")
        var a = s
        try r.apply(.collect(piece: 0, target: .auto), to: &a)
        XCTAssertEqual(a.slots[1]?.filled, [0])
        try r.apply(.collect(piece: 0, target: .slot(0)), to: &s)
        XCTAssertEqual(s.completed, 1, "dragging into the category container fills it")
        XCTAssertThrowsError(try r.apply(.collect(piece: 2, target: .tray), to: &s)) {
            XCTAssertEqual($0 as? MoveError, .trayTargetButContainerAccepts, "items that fit can't be parked")
        }
        XCTAssertThrowsError(try r.apply(.collect(piece: 1, target: .slot(1)), to: &s)) {
            XCTAssertEqual($0 as? MoveError, .slotDoesNotAccept)
        }
    }

    func testMaterialBinOnlyTakesUnambiguousMaterial() {
        // measuring_cup is glass (binnable); salt_shaker is glass but marked mixed (not binnable).
        let pieces = ["measuring_cup", "water_glass", "salt_shaker"].enumerated().map { Fixture.piece($1, $0) }
        let l = Fixture.level(pieces, [(.material("glass"), 2), (.kind("salt_shaker"), 1)], slots: 2, tray: 3)
        let r = Rules(l)
        let s = r.initialState()
        XCTAssertEqual(r.acceptingSlots(for: 0, in: s), [0])
        XCTAssertEqual(r.acceptingSlots(for: 2, in: s), [1], "mixed-material salt shaker never goes in the glass bin")
    }

    func testOutfitSetTakesOneOfEachCategory() throws {
        let pieces = ["tshirt", "sweater", "jeans", "sneaker"].enumerated().map { Fixture.piece($1, $0) }
        let l = Fixture.level(pieces, [(.set(["tops", "bottoms", "footwear"]), 3), (.kind("sweater"), 1)], slots: 1, tray: 3)
        let r = Rules(l)
        var s = r.initialState()
        try r.apply(.collect(piece: 0, target: .auto), to: &s)
        XCTAssertTrue(r.acceptingSlots(for: 1, in: s).isEmpty, "a second top doesn't fit the outfit")
        try r.apply(.collect(piece: 1, target: .auto), to: &s)
        XCTAssertEqual(s.tray, [1])
        try r.apply(.collect(piece: 2, target: .auto), to: &s)
        try r.apply(.collect(piece: 3, target: .auto), to: &s)
        XCTAssertEqual(s.outcome, .won)
    }

    func testCompartmentMustBeUnblockedAndOpened() throws {
        var pieces = ["mug", "mug", "mug"].enumerated().map { Fixture.piece($1, $0) }
        pieces[0].compartment = 0
        let comp = Compartment(style: .drawer, x: 500, y: 880, w: 300, h: 190, blockers: [2], contents: [0])
        let l = Fixture.level(pieces, [(.kind("mug"), 3)], slots: 1, tray: 3, compartments: [comp])
        let r = Rules(l)
        var s = r.initialState()
        XCTAssertFalse(r.isFree(0, in: s))
        XCTAssertFalse(r.canOpen(0, in: s))
        XCTAssertThrowsError(try r.apply(.open(compartment: 0), to: &s)) { XCTAssertEqual($0 as? MoveError, .compartmentBlocked) }
        try r.apply(.collect(piece: 2, target: .auto), to: &s)
        XCTAssertTrue(r.canOpen(0, in: s))
        XCTAssertEqual(try r.apply(.open(compartment: 0), to: &s), [.opened(compartment: 0)])
        XCTAssertTrue(r.isFree(0, in: s))
    }

    func testGrimeNeedsWipeWhenNotAutoWiping() throws {
        var pieces = Fixture.simple().pieces
        pieces[0].grime = 1
        let r = Rules(Fixture.level(pieces, [(.kind("mug"), 3), (.kind("plate"), 3)], slots: 1, tray: 3))
        var s = r.initialState()
        XCTAssertThrowsError(try r.apply(.collect(piece: 0, target: .auto), to: &s, autoWipe: false)) { XCTAssertEqual($0 as? MoveError, .needsWipe) }
        XCTAssertEqual(try r.apply(.wipe(piece: 0), to: &s), [.wiped(piece: 0)])
        XCTAssertThrowsError(try r.apply(.wipe(piece: 0), to: &s)) { XCTAssertEqual($0 as? MoveError, .alreadyClean) }
        try r.apply(.collect(piece: 0, target: .auto), to: &s, autoWipe: false)
        XCTAssertTrue(s.isRemoved(0))
    }

    func testStainsMustBeScrubbedToWin() throws {
        let stain = Stain(x: 100, y: 100, r: 40, blockers: [0])
        let pieces = ["mug", "mug", "mug"].enumerated().map { Fixture.piece($1, $0) }
        let r = Rules(Fixture.level(pieces, [(.kind("mug"), 3)], slots: 1, tray: 3, stains: [stain]))
        var s = r.initialState()
        XCTAssertFalse(r.canScrub(0, in: s))
        for p in 0..<3 { try r.apply(.collect(piece: p, target: .auto), to: &s) }
        XCTAssertEqual(s.outcome, .playing, "containers are done but the floor isn't")
        XCTAssertTrue(r.hasSafeMove(in: s))
        let e = try r.apply(.scrub(stain: 0), to: &s)
        XCTAssertEqual(e, [.scrubbed(stain: 0), .won])
    }

    func testMagnetPullsBuriedItems() throws {
        var pieces = ["mug", "mug", "mug", "plate", "plate", "plate"].enumerated().map { Fixture.piece($1, $0) }
        pieces[0].blockers = [3]; pieces[1].blockers = [4]
        let r = Rules(Fixture.level(pieces, [(.kind("mug"), 3), (.kind("plate"), 3)], slots: 1, tray: 3))
        var s = r.initialState()
        let e = try r.apply(.booster(.magnet), to: &s)
        XCTAssertTrue(e.contains(.containerCompleted(slot: 0, spec: 0)))
        XCTAssertTrue(s.isRemoved(0) && s.isRemoved(1) && s.isRemoved(2))
    }

    func testExtraSlotRevivesNoRoom() throws {
        var pieces = ["mug", "mug", "mug", "plate", "plate", "plate", "apple", "apple", "apple"].enumerated().map { Fixture.piece($1, $0) }
        for m in 0..<3 { pieces[m].blockers = [6] }
        let r = Rules(Fixture.level(pieces, [(.kind("mug"), 3), (.kind("plate"), 3), (.kind("apple"), 3)], slots: 1, tray: 3))
        var s = r.initialState()
        for p in [3, 4, 5] { try r.apply(.collect(piece: p, target: .auto), to: &s) }
        XCTAssertEqual(s.outcome, .lost(.noRoom))
        try r.apply(.booster(.extraSlot), to: &s)
        XCTAssertEqual(s.outcome, .playing)
        XCTAssertEqual(r.capacity(s), 4)
        try r.apply(.collect(piece: 6, target: .auto), to: &s)
        XCTAssertEqual(s.tray.count, 4)
    }

    func testMoveCodesRoundTrip() {
        let moves: [Move] = [.collect(piece: 3, target: .auto), .collect(piece: 12, target: .tray),
                             .collect(piece: 7, target: .slot(2)), .open(compartment: 1), .wipe(piece: 4),
                             .scrub(stain: 2), .booster(.magnet), .booster(.extraSlot)]
        for m in moves { XCTAssertEqual(Move(code: m.code), m) }
        XCTAssertNil(Move(code: "zz"))
        let rules: [ContainerRule] = [.kind("mug"), .category("fruit"), .material("glass"), .set(["tops", "bottoms"])]
        for r in rules { XCTAssertEqual(ContainerRule(code: r.code), r) }
    }

    func testLevelJSONRoundTrip() throws {
        var l = Fixture.simple()
        l.stains = [Stain(x: 1, y: 2, r: 3, blockers: [0])]
        let data = try JSONEncoder().encode(l)
        XCTAssertEqual(try JSONDecoder().decode(Level.self, from: data), l)
    }
}
