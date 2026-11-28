import Foundation

/// Fixed-size bit set for up to 256 pieces. Value type, cheap to copy and hash.
public struct PieceSet: Hashable, Sendable {
    public static let capacity = 256
    private var w0: UInt64 = 0, w1: UInt64 = 0, w2: UInt64 = 0, w3: UInt64 = 0

    public init() {}

    @inline(__always) public func contains(_ i: Int) -> Bool {
        let bit = UInt64(1) << UInt64(i & 63)
        switch i >> 6 {
        case 0: return w0 & bit != 0
        case 1: return w1 & bit != 0
        case 2: return w2 & bit != 0
        default: return w3 & bit != 0
        }
    }

    @inline(__always) public mutating func insert(_ i: Int) {
        let bit = UInt64(1) << UInt64(i & 63)
        switch i >> 6 {
        case 0: w0 |= bit
        case 1: w1 |= bit
        case 2: w2 |= bit
        default: w3 |= bit
        }
    }

    public var count: Int { w0.nonzeroBitCount + w1.nonzeroBitCount + w2.nonzeroBitCount + w3.nonzeroBitCount }
}

public enum LossReason: String, Hashable, Sendable, Codable {
    /// An item that fits no open container was collected while the tray was full.
    case trayOverflow
    /// No remaining item fits an open container and the tray is full.
    case noRoom
    /// Speed mode timer ran out.
    case timeUp
}

public enum Outcome: Hashable, Sendable {
    case playing
    case won
    case lost(LossReason)
}

/// An open container on the shelf.
public struct Slot: Hashable, Sendable {
    public var spec: Int
    public var filled: [Int]
    /// Categories already used, for outfit-set containers (bit per set entry).
    public var setMask: UInt8 = 0
}

/// Everything that changes during play. A value type: undo is just keeping old copies.
public struct GameState: Hashable, Sendable {
    public internal(set) var removed = PieceSet()
    public internal(set) var wiped = PieceSet()
    public internal(set) var opened: UInt64 = 0
    public internal(set) var scrubbed: UInt64 = 0
    public internal(set) var tray: [Int] = []
    public internal(set) var slots: [Slot?]
    public internal(set) var nextSpec = 0
    public internal(set) var completed = 0
    public internal(set) var outcome: Outcome = .playing
    public internal(set) var moveCount = 0
    /// Highest tray occupancy reached (used for stars and difficulty metrics).
    public internal(set) var peakTray = 0
    /// Temporary extra tray slots from the Extra Slot booster (this level only).
    public internal(set) var bonusTray = 0

    init(slotCount: Int) { slots = Array(repeating: nil, count: slotCount) }

    public func isOpened(_ c: Int) -> Bool { opened & (UInt64(1) << UInt64(c)) != 0 }
    public func isRemoved(_ p: Int) -> Bool { removed.contains(p) }
    public func isWiped(_ p: Int) -> Bool { wiped.contains(p) }
    public func isScrubbed(_ st: Int) -> Bool { scrubbed & (UInt64(1) << UInt64(st)) != 0 }
}

/// Events emitted by a move, in the order the UI should animate them.
public enum GameEvent: Hashable, Sendable {
    case wiped(piece: Int)
    case scrubbed(stain: Int)
    case opened(compartment: Int)
    case placed(piece: Int, slot: Int)
    case toTray(piece: Int, index: Int)
    case trayToContainer(piece: Int, fromIndex: Int, slot: Int)
    case containerCompleted(slot: Int, spec: Int)
    case containerArrived(slot: Int, spec: Int)
    case won
    case lost(LossReason)
}

public enum MoveError: Error, Hashable, Sendable {
    case gameOver
    case notFree
    case noSuchPiece
    case noSuchCompartment
    case noSuchStain
    case stainCovered
    case alreadyScrubbed
    case compartmentBlocked
    case alreadyOpen
    case alreadyClean
    case slotDoesNotAccept
    case trayTargetButContainerAccepts
    case needsWipe
    /// Mistake Shield refused a move that would overflow the tray.
    case shieldRefusedOverflow
}

/// A level prepared for fast rule evaluation (integer ids, precomputed relations).
/// Immutable and shareable across threads.
public final class Rules: @unchecked Sendable {
    public let level: Level
    public let pieceCount: Int
    public let compartmentCount: Int
    public let stainCount: Int
    let stainBlockers: [[Int]]
    let kindOf: [Int]
    let catOf: [Int]
    let matOf: [Int]
    let matOK: [Bool]
    let blockers: [[Int]]
    let dependents: [[Int]]
    let compartmentOf: [Int]
    let compartmentBlockers: [[Int]]
    let grimy: [Bool]
    let specs: [CSpec]
    public let kindIDs: [String]

    enum CRule: Hashable {
        case kind(Int), category(Int), material(Int), set([Int])
    }

    struct CSpec {
        let rule: CRule
        let capacity: Int
        let priority: Int
    }

    public enum CompileError: Error, CustomStringConvertible {
        case unknownKind(String)
        case tooManyPieces(Int)
        case tooManyCompartments(Int)
        case badReference(String)
        public var description: String {
            switch self {
            case .unknownKind(let k): return "unknown kind \(k)"
            case .tooManyPieces(let n): return "too many pieces (\(n))"
            case .tooManyCompartments(let n): return "too many compartments (\(n))"
            case .badReference(let s): return "bad reference: \(s)"
            }
        }
    }

    public init(level: Level, catalog: Catalog = .shared) throws {
        self.level = level
        let n = level.pieces.count
        guard n <= PieceSet.capacity else { throw CompileError.tooManyPieces(n) }
        guard level.compartments.count <= 32, level.stains.count <= 32 else { throw CompileError.tooManyCompartments(level.compartments.count) }
        pieceCount = n
        compartmentCount = level.compartments.count
        stainCount = level.stains.count
        stainBlockers = level.stains.map { $0.blockers }

        var kindIdx: [String: Int] = [:], kindList: [String] = []
        var catIdx: [String: Int] = [:]
        var matIdx: [String: Int] = [:]
        func intern(_ s: String, _ map: inout [String: Int]) -> Int {
            if let i = map[s] { return i }
            let i = map.count; map[s] = i; return i
        }
        var kOf = [Int](), cOf = [Int](), mOf = [Int](), mOK = [Bool]()
        for p in level.pieces {
            guard let info = catalog.kind(p.kind) else { throw CompileError.unknownKind(p.kind) }
            if kindIdx[p.kind] == nil { kindList.append(p.kind) }
            kOf.append(intern(p.kind, &kindIdx))
            cOf.append(intern(info.category, &catIdx))
            mOf.append(intern(info.material, &matIdx))
            mOK.append(info.materialBinnable)
        }
        kindOf = kOf; catOf = cOf; matOf = mOf; matOK = mOK; kindIDs = kindList

        var deps = Array(repeating: [Int](), count: n)
        var blk = [[Int]]()
        for (i, p) in level.pieces.enumerated() {
            for b in p.blockers {
                guard b >= 0, b < n, b != i else { throw CompileError.badReference("piece \(i) blocker \(b)") }
                deps[b].append(i)
            }
            blk.append(p.blockers)
        }
        blockers = blk; dependents = deps
        compartmentOf = level.pieces.map { $0.compartment }
        for (i, c) in compartmentOf.enumerated() where c >= level.compartments.count {
            throw CompileError.badReference("piece \(i) compartment \(c)")
        }
        compartmentBlockers = level.compartments.map { $0.blockers }
        grimy = level.pieces.map { $0.grime > 0 }

        specs = level.containers.map { spec in
            let rule: CRule
            switch spec.rule {
            case .kind(let k): rule = .kind(kindIdx[k] ?? -1)
            case .category(let c): rule = .category(catIdx[c] ?? -1)
            case .material(let m): rule = .material(matIdx[m] ?? -1)
            case .set(let cats): rule = .set(cats.map { catIdx[$0] ?? -1 })
            }
            return CSpec(rule: rule, capacity: spec.capacity, priority: spec.rule.priority)
        }
    }

    // MARK: - Queries

    public func initialState() -> GameState {
        var s = GameState(slotCount: max(1, level.activeSlots))
        var events: [GameEvent] = []
        settle(&s, &events)
        return s
    }

    @inline(__always) public func isFree(_ p: Int, in s: GameState) -> Bool {
        if s.removed.contains(p) { return false }
        let c = compartmentOf[p]
        if c >= 0 && !s.isOpened(c) { return false }
        for b in blockers[p] where !s.removed.contains(b) { return false }
        return true
    }

    public func canOpen(_ c: Int, in s: GameState) -> Bool {
        guard c >= 0, c < compartmentCount, !s.isOpened(c) else { return false }
        for b in compartmentBlockers[c] where !s.removed.contains(b) { return false }
        return true
    }

    public func canScrub(_ st: Int, in s: GameState) -> Bool {
        guard st >= 0, st < stainCount, !s.isScrubbed(st) else { return false }
        for b in stainBlockers[st] where !s.removed.contains(b) { return false }
        return true
    }

    var allStainsClean: Bool { stainCount == 0 }
    func stainsClean(_ s: GameState) -> Bool { s.scrubbed.nonzeroBitCount == stainCount }

    public func freePieces(in s: GameState) -> [Int] {
        (0..<pieceCount).filter { isFree($0, in: s) }
    }

    @inline(__always) func accepts(_ slot: Slot, _ p: Int) -> Bool {
        let spec = specs[slot.spec]
        guard slot.filled.count < spec.capacity else { return false }
        switch spec.rule {
        case .kind(let k): return kindOf[p] == k
        case .category(let c): return catOf[p] == c
        case .material(let m): return matOf[p] == m && matOK[p]
        case .set(let cats):
            for (i, c) in cats.enumerated() where c == catOf[p] && slot.setMask & (1 << UInt8(i)) == 0 { return true }
            return false
        }
    }

    /// Slots that would accept piece `p` right now, best first.
    public func acceptingSlots(for p: Int, in s: GameState) -> [Int] {
        var result: [(Int, Int)] = []
        for (i, slot) in s.slots.enumerated() {
            if let slot, accepts(slot, p) { result.append((specs[slot.spec].priority, i)) }
        }
        return result.sorted { $0 < $1 }.map { $0.1 }
    }

    @inline(__always) func bestSlot(for p: Int, in s: GameState) -> Int? {
        var best: Int? = nil, bestPri = Int.max
        for (i, slot) in s.slots.enumerated() {
            guard let slot, accepts(slot, p) else { continue }
            let pri = specs[slot.spec].priority
            if pri < bestPri { bestPri = pri; best = i }
        }
        return best
    }

    public var trayCapacity: Int { level.trayCapacity }
    @inline(__always) public func capacity(_ s: GameState) -> Int { level.trayCapacity + s.bonusTray }

    // MARK: - Boosters (optional; never required to win)

    /// Extra Slot booster: one more tray slot for the rest of this level.
    public func grantExtraSlot(_ s: inout GameState) -> [GameEvent] {
        s.bonusTray += 1
        // Continuing after "no room" (e.g. the rewarded "continue" offer). An overflow loss is
        // continued by undoing the losing move first (GameSession does that).
        if s.outcome == .lost(.noRoom) { s.outcome = .playing }
        return []
    }

    /// Magnet booster: fills the best open container with matching items from anywhere on
    /// the field (including buried ones and ones in closed compartments). Items resting on a
    /// pulled item simply stay where they are.
    public func applyMagnet(_ s: inout GameState) -> [GameEvent] {
        guard s.outcome == .playing else { return [] }
        var events: [GameEvent] = []
        // Pick the open container that the field can help the most, leftmost first.
        var bestSlot: Int? = nil, bestCount = 0
        for (i, slot) in s.slots.enumerated() {
            guard let slot else { continue }
            var trial = slot, n = 0
            for p in 0..<pieceCount where !s.removed.contains(p) && accepts(trial, p) {
                place(p, intoSlot: &trial); n += 1
            }
            if n > bestCount { bestCount = n; bestSlot = i }
        }
        guard let target = bestSlot else { return [] }
        for p in 0..<pieceCount where !s.removed.contains(p) {
            guard let slot = s.slots[target], accepts(slot, p) else { continue }
            if grimy[p] && !s.wiped.contains(p) { s.wiped.insert(p); events.append(.wiped(piece: p)) }
            place(p, into: target, &s)
            s.removed.insert(p)
            events.append(.placed(piece: p, slot: target))
        }
        s.moveCount += 1
        settle(&s, &events)
        return events
    }

    /// Whether `move` would lose the level by overflowing the tray.
    public func wouldOverflow(_ move: Move, in s: GameState) -> Bool {
        guard case .collect(let p, let target) = move, isFree(p, in: s) else { return false }
        if case .slot = target { return false }
        return bestSlot(for: p, in: s) == nil && s.tray.count >= capacity(s)
    }

    /// True if at least one move exists that neither overflows nor is a no-op.
    public func hasSafeMove(in s: GameState) -> Bool {
        guard s.outcome == .playing else { return false }
        // Once every container is done only stains remain, and all of them are uncovered.
        if s.completed == specs.count { return true }
        for c in 0..<compartmentCount where canOpen(c, in: s) { return true }
        let traySpace = s.tray.count < capacity(s)
        for p in 0..<pieceCount where isFree(p, in: s) {
            if traySpace || bestSlot(for: p, in: s) != nil { return true }
        }
        return false
    }

    /// All legal, non-losing moves (wipes are folded into collects).
    public func safeMoves(in s: GameState) -> [Move] {
        guard s.outcome == .playing else { return [] }
        var moves: [Move] = []
        for c in 0..<compartmentCount where canOpen(c, in: s) { moves.append(.open(compartment: c)) }
        for st in 0..<stainCount where canScrub(st, in: s) { moves.append(.scrub(stain: st)) }
        let traySpace = s.tray.count < capacity(s)
        for p in 0..<pieceCount where isFree(p, in: s) {
            let slots = acceptingSlots(for: p, in: s)
            if slots.isEmpty {
                if traySpace { moves.append(.collect(piece: p, target: .tray)) }
            } else {
                for sl in slots { moves.append(.collect(piece: p, target: .slot(sl))) }
            }
        }
        return moves
    }

    // MARK: - Applying moves

    /// Applies a move. With `shield` on, a move that would overflow the tray is refused
    /// instead of losing the level (Mistake Shield). Grime is wiped automatically when
    /// `autoWipe` is true (used by the solver and hint replays).
    @discardableResult
    public func apply(_ move: Move, to s: inout GameState, shield: Bool = false, autoWipe: Bool = true) throws -> [GameEvent] {
        if case .booster(let b) = move {
            switch b {
            case .extraSlot: return grantExtraSlot(&s)
            case .magnet:
                guard s.outcome == .playing else { throw MoveError.gameOver }
                return applyMagnet(&s)
            }
        }
        guard s.outcome == .playing else { throw MoveError.gameOver }
        var events: [GameEvent] = []
        switch move {
        case .booster: return []
        case .open(let c):
            guard c >= 0, c < compartmentCount else { throw MoveError.noSuchCompartment }
            guard !s.isOpened(c) else { throw MoveError.alreadyOpen }
            guard canOpen(c, in: s) else { throw MoveError.compartmentBlocked }
            s.opened |= UInt64(1) << UInt64(c)
            events.append(.opened(compartment: c))
        case .wipe(let p):
            guard p >= 0, p < pieceCount else { throw MoveError.noSuchPiece }
            guard isFree(p, in: s) else { throw MoveError.notFree }
            guard grimy[p], !s.wiped.contains(p) else { throw MoveError.alreadyClean }
            s.wiped.insert(p)
            events.append(.wiped(piece: p))
            s.moveCount += 1
            return events // wiping never changes containers or outcome
        case .scrub(let st):
            guard st >= 0, st < stainCount else { throw MoveError.noSuchStain }
            guard !s.isScrubbed(st) else { throw MoveError.alreadyScrubbed }
            guard canScrub(st, in: s) else { throw MoveError.stainCovered }
            s.scrubbed |= UInt64(1) << UInt64(st)
            events.append(.scrubbed(stain: st))
            s.moveCount += 1
            if s.completed == specs.count && stainsClean(s) {
                s.outcome = .won
                events.append(.won)
            }
            return events
        case .collect(let p, let target):
            guard p >= 0, p < pieceCount else { throw MoveError.noSuchPiece }
            guard isFree(p, in: s) else { throw MoveError.notFree }
            if grimy[p] && !s.wiped.contains(p) {
                guard autoWipe else { throw MoveError.needsWipe }
                s.wiped.insert(p)
                events.append(.wiped(piece: p))
            }
            let destination: Int?
            switch target {
            case .auto: destination = bestSlot(for: p, in: s)
            case .slot(let i):
                guard i >= 0, i < s.slots.count, let slot = s.slots[i], accepts(slot, p) else { throw MoveError.slotDoesNotAccept }
                destination = i
            case .tray:
                guard bestSlot(for: p, in: s) == nil else { throw MoveError.trayTargetButContainerAccepts }
                destination = nil
            }
            if let d = destination {
                place(p, into: d, &s)
                s.removed.insert(p)
                events.append(.placed(piece: p, slot: d))
            } else {
                if s.tray.count >= capacity(s) {
                    if shield { throw MoveError.shieldRefusedOverflow }
                    s.removed.insert(p)
                    s.moveCount += 1
                    s.outcome = .lost(.trayOverflow)
                    events.append(.lost(.trayOverflow))
                    return events
                }
                s.removed.insert(p)
                s.tray.append(p)
                s.peakTray = max(s.peakTray, s.tray.count)
                events.append(.toTray(piece: p, index: s.tray.count - 1))
            }
        }
        s.moveCount += 1
        settle(&s, &events)
        return events
    }

    /// Marks the level lost because a Speed-mode timer ran out.
    public func timeUp(_ s: inout GameState) -> [GameEvent] {
        guard s.outcome == .playing else { return [] }
        s.outcome = .lost(.timeUp)
        return [.lost(.timeUp)]
    }

    @inline(__always) private func place(_ p: Int, into slotIndex: Int, _ s: inout GameState) {
        guard var slot = s.slots[slotIndex] else { return }
        place(p, intoSlot: &slot)
        s.slots[slotIndex] = slot
    }

    @inline(__always) private func place(_ p: Int, intoSlot slot: inout Slot) {
        if case .set(let cats) = specs[slot.spec].rule {
            for (i, c) in cats.enumerated() where c == catOf[p] && slot.setMask & (1 << UInt8(i)) == 0 {
                slot.setMask |= 1 << UInt8(i)
                break
            }
        }
        slot.filled.append(p)
    }

    /// Completes full containers, brings in the next ones, and lets tray items flow into
    /// any container that now accepts them, until nothing changes.
    func settle(_ s: inout GameState, _ events: inout [GameEvent]) {
        var changed = true
        while changed {
            changed = false
            for i in s.slots.indices {
                if let slot = s.slots[i], slot.filled.count >= specs[slot.spec].capacity {
                    events.append(.containerCompleted(slot: i, spec: slot.spec))
                    s.slots[i] = nil
                    s.completed += 1
                    changed = true
                }
            }
            for i in s.slots.indices where s.slots[i] == nil && s.nextSpec < specs.count {
                s.slots[i] = Slot(spec: s.nextSpec, filled: [])
                events.append(.containerArrived(slot: i, spec: s.nextSpec))
                s.nextSpec += 1
                changed = true
            }
            if !changed {
                for (ti, p) in s.tray.enumerated() {
                    if let d = bestSlot(for: p, in: s) {
                        s.tray.remove(at: ti)
                        place(p, into: d, &s)
                        events.append(.trayToContainer(piece: p, fromIndex: ti, slot: d))
                        changed = true
                        break
                    }
                }
            }
        }
        if s.completed == specs.count && stainsClean(s) {
            s.outcome = .won
            events.append(.won)
        } else if !hasSafeMove(in: s) {
            s.outcome = .lost(.noRoom)
            events.append(.lost(.noRoom))
        }
    }

    // MARK: - Solver support

    /// Search key: everything that affects future play, with interchangeable tray items
    /// reduced to their kinds.
    struct Key: Hashable {
        let removed: PieceSet
        let opened: UInt64
        let tray: [Int16]
        let slots: [Int32]
        let next: Int
    }

    func key(_ s: GameState) -> Key {
        var tray = s.tray.map { Int16(kindOf[$0]) }
        tray.sort()
        let slots = s.slots.map { slot -> Int32 in
            guard let slot else { return -1 }
            return Int32(slot.spec) << 12 | Int32(slot.filled.count) << 8 | Int32(slot.setMask)
        }
        return Key(removed: s.removed, opened: s.opened | (s.scrubbed << 32), tray: tray, slots: slots, next: s.nextSpec)
    }

    /// Index of the first queued or open container that could take piece `p` (lower = sooner).
    func neededSoon(_ p: Int, in s: GameState) -> Int {
        for slot in s.slots {
            if let slot, staticAccepts(slot.spec, p) { return 0 }
        }
        var i = s.nextSpec
        while i < specs.count {
            if staticAccepts(i, p) { return 1 + i - s.nextSpec }
            i += 1
        }
        return 1000
    }

    @inline(__always) func staticAccepts(_ spec: Int, _ p: Int) -> Bool {
        switch specs[spec].rule {
        case .kind(let k): return kindOf[p] == k
        case .category(let c): return catOf[p] == c
        case .material(let m): return matOf[p] == m && matOK[p]
        case .set(let cats): return cats.contains(catOf[p])
        }
    }

    func isKindRule(_ spec: Int) -> Bool { if case .kind = specs[spec].rule { return true } else { return false } }
}
