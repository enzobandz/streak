/// Deterministic, platform-independent pseudo-random generator.
///
/// Level generation must produce bit-identical results on every device and on
/// the Linux build machine, so the engine never uses `SystemRandomNumberGenerator`,
/// floating point layout math, or dictionary/set iteration order during generation.
public struct SeededRandom: RandomNumberGenerator, Sendable {
    private var s0: UInt64, s1: UInt64, s2: UInt64, s3: UInt64

    public init(seed: UInt64) {
        var sm = SplitMix64(state: seed)
        s0 = sm.next(); s1 = sm.next(); s2 = sm.next(); s3 = sm.next()
        if s0 | s1 | s2 | s3 == 0 { s0 = 0x9E37_79B9_7F4A_7C15 }
    }

    /// xoshiro256** 1.0
    public mutating func next() -> UInt64 {
        let result = rotl(s1 &* 5, 7) &* 9
        let t = s1 << 17
        s2 ^= s0; s3 ^= s1; s1 ^= s2; s0 ^= s3
        s2 ^= t
        s3 = rotl(s3, 45)
        return result
    }

    private func rotl(_ x: UInt64, _ k: UInt64) -> UInt64 { (x << k) | (x >> (64 - k)) }

    /// Uniform integer in `0..<bound` without modulo bias (Lemire's method).
    public mutating func int(_ bound: Int) -> Int {
        precondition(bound > 0, "bound must be positive")
        let b = UInt64(bound)
        var m = next().multipliedFullWidth(by: b)
        if m.low < b {
            let threshold = (0 &- b) % b
            while m.low < threshold { m = next().multipliedFullWidth(by: b) }
        }
        return Int(m.high)
    }

    /// Uniform integer in a closed range.
    public mutating func int(in range: ClosedRange<Int>) -> Int {
        range.lowerBound + int(range.upperBound - range.lowerBound + 1)
    }

    /// True with probability `percent`/100.
    public mutating func chance(_ percent: Int) -> Bool { int(100) < percent }

    public mutating func pick<T>(_ items: [T]) -> T {
        precondition(!items.isEmpty)
        return items[int(items.count)]
    }

    /// Deterministic Fisher-Yates shuffle.
    public mutating func shuffle<T>(_ items: inout [T]) {
        guard items.count > 1 else { return }
        for i in stride(from: items.count - 1, to: 0, by: -1) {
            let j = int(i + 1)
            if i != j { items.swapAt(i, j) }
        }
    }

    public mutating func shuffled<T>(_ items: [T]) -> [T] {
        var copy = items
        shuffle(&copy)
        return copy
    }

    /// Approximately normal integer offset in -spread...spread (sum of three uniforms).
    public mutating func bell(_ spread: Int) -> Int {
        guard spread > 0 else { return 0 }
        let a = int(in: -spread...spread), b = int(in: -spread...spread), c = int(in: -spread...spread)
        return (a + b + c) / 3
    }

    /// Derive an independent child seed, e.g. per level or per retry.
    public static func derive(_ seed: UInt64, _ salt: UInt64) -> UInt64 {
        var sm = SplitMix64(state: seed ^ (salt &* 0xD1B5_4A32_D192_ED03))
        _ = sm.next()
        return sm.next()
    }
}

struct SplitMix64 {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

/// Stable FNV-1a hash (Swift's `Hasher` is randomly seeded per process, so it can't
/// be used for anything persisted or compared across runs).
public enum StableHash {
    public static func fnv1a(_ bytes: [UInt8]) -> UInt64 {
        var h: UInt64 = 0xCBF2_9CE4_8422_2325
        for b in bytes { h ^= UInt64(b); h = h &* 0x0000_0100_0000_01B3 }
        return h
    }
    public static func fnv1a(_ string: String) -> UInt64 { fnv1a(Array(string.utf8)) }
}
