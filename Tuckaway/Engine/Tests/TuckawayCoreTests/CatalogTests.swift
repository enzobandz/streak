import XCTest
@testable import TuckawayCore

final class CatalogTests: XCTestCase {
    let c = Catalog.shared

    func testContentVolume() {
        XCTAssertGreaterThanOrEqual(c.environments.count, 30)
        XCTAssertGreaterThanOrEqual(c.kinds.count, 250)
        XCTAssertEqual(c.languages, ["en", "es", "fr", "de", "pt-BR", "ja", "ko", "zh-Hans", "zh-Hant"])
    }

    func testEveryReferenceResolvesAndEveryNameIsLocalised() {
        for k in c.kinds {
            XCTAssertNotNil(c.category(k.category), k.id)
            XCTAssertNotNil(c.material(k.material), k.id)
            for lang in c.languages { XCTAssertFalse((k.names[lang] ?? "").isEmpty, "\(k.id) missing \(lang)") }
        }
        for e in c.environments {
            XCTAssertGreaterThanOrEqual(e.kinds.count, 10, e.id)
            for k in e.kinds { XCTAssertNotNil(c.kind(k), "\(e.id): \(k)") }
        }
    }

    func testNamesAreUnambiguousPerLanguage() {
        for lang in c.languages {
            let names = c.kinds.map { $0.names[lang]!.lowercased() }
            XCTAssertEqual(Set(names).count, names.count, "duplicate object name in \(lang)")
        }
    }

    func testLocalisationFallback() {
        let mug = c.kind("mug")!.names
        XCTAssertEqual(Catalog.localized(mug, language: "es-MX"), "Taza")
        XCTAssertEqual(Catalog.localized(mug, language: "pt-PT"), "Caneca")
        XCTAssertEqual(Catalog.localized(mug, language: "zh-Hant-TW"), "馬克杯")
        XCTAssertEqual(Catalog.localized(mug, language: "zh-CN"), "马克杯")
        XCTAssertEqual(Catalog.localized(mug, language: "it"), "Mug")
    }

    func testMaterialBinsOnlyUseBinnableMaterials() {
        for k in c.kinds where k.materialBinnable {
            XCTAssertTrue(c.material(k.material)!.binnable, k.id)
        }
    }
}

final class LibraryTests: XCTestCase {
    func testShippedLibraryIsCompleteAndEveryStoredSolutionWins() throws {
        let lib = try XCTUnwrap(LevelLibrary.bundled, "levels.json missing: run tuckaway-tool campaign")
        var total = 0
        for pack in PackID.allCases {
            let levels = lib.levels(pack)
            XCTAssertEqual(levels.count, pack.levelCount, pack.rawValue)
            XCTAssertEqual(Set(levels.map { $0.fingerprint }).count, levels.count, "duplicates in \(pack.rawValue)")
            for level in levels {
                let rules = try Rules(level: level)
                let end = Solver.replay(try XCTUnwrap(level.solution), rules: rules)
                XCTAssertEqual(end?.outcome, .won, level.id)
                XCTAssertNotNil(level.metrics)
            }
            total += levels.count
        }
        XCTAssertGreaterThanOrEqual(total, 1000)
    }

    func testEveryTenthShippedLevelRevalidatesFromScratch() throws {
        let lib = try XCTUnwrap(LevelLibrary.bundled)
        for pack in PackID.allCases {
            for level in lib.levels(pack).enumerated().filter({ $0.offset % 10 == 0 }).map({ $0.element }) {
                let r = LevelValidator().validate(level, measure: false)
                XCTAssertTrue(r.isValid, "\(level.id): \(r.errors)")
            }
        }
    }

    func testMechanicsAreIntroducedBeforeUse() throws {
        let classic = try XCTUnwrap(LevelLibrary.bundled).levels(.classic)
        var introducedAt: [Mechanic: Int] = [:]
        for (i, l) in classic.enumerated() { if let m = l.introduces { introducedAt[m] = i } }
        for m in [Mechanic.drawers, .categoryBins, .grime, .materialBins, .capacities, .outfitSets] {
            let first = try XCTUnwrap(classic.firstIndex { $0.uses(m) }, "\(m) never used")
            XCTAssertEqual(first, introducedAt[m], "\(m) used before its tutorial")
        }
        XCTAssertTrue(classic[0...9].allSatisfy { $0.metrics!.casualWinRate >= 40 }, "first chapter is forgiving")
    }

    func testDifficultyRisesAcrossTheCampaign() throws {
        let classic = try XCTUnwrap(LevelLibrary.bundled).levels(.classic)
        func median(_ r: Range<Int>) -> Int { classic[r].map { $0.metrics!.score }.sorted()[r.count / 2] }
        XCTAssertLessThan(median(0..<100), median(400..<500))
        XCTAssertLessThan(median(100..<200), median(900..<1000))
    }
}
