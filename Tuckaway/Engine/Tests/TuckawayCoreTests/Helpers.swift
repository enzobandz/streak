import Foundation
@testable import TuckawayCore

/// Builds small hand-made levels for rule tests.
enum Fixture {
    static func piece(_ kind: String, _ i: Int, layer: Int? = nil, blockers: [Int] = [], compartment: Int = -1, grime: Int = 0) -> Piece {
        Piece(kind: kind, x: 100 + (i % 8) * 100, y: 100 + (i / 8) * 100, rotation: 0, layer: layer ?? i,
              compartment: compartment, grime: grime, blockers: blockers)
    }

    static func level(_ pieces: [Piece], _ containers: [(ContainerRule, Int)], slots: Int, tray: Int,
                      compartments: [Compartment] = [], stains: [Stain] = [], id: String = "fixture") -> Level {
        var l = Level(id: id, seed: 1, environment: "luxury_kitchen", pieces: pieces, compartments: compartments,
                      containers: containers.map { ContainerSpec(rule: $0.0, capacity: $0.1, style: .basket) },
                      activeSlots: slots, trayCapacity: tray)
        l.stains = stains
        return l
    }

    /// 3 mugs + 3 plates, one container at a time.
    static func simple(tray: Int = 3) -> Level {
        let pieces = ["mug", "mug", "mug", "plate", "plate", "plate"].enumerated().map { piece($1, $0) }
        return level(pieces, [(.kind("mug"), 3), (.kind("plate"), 3)], slots: 1, tray: tray)
    }
}

extension Rules {
    convenience init(_ level: Level) { try! self.init(level: level) }
}
