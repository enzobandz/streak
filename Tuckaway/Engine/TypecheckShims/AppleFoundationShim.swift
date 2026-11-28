// Linux-only stand-ins for Apple Foundation APIs, used solely to type-check app files that
// depend on Foundation + TuckawayCore (never shipped). See Docs/TEST_RESULTS.md.
import Foundation
extension String {
    struct LocalizationValue: ExpressibleByStringInterpolation {
        struct StringInterpolation: StringInterpolationProtocol {
            var s = ""
            init(literalCapacity: Int, interpolationCount: Int) {}
            mutating func appendLiteral(_ literal: String) { s += literal }
            mutating func appendInterpolation<T>(_ value: T) { s += "\(value)" }
        }
        let s: String
        init(stringLiteral value: String) { s = value }
        init(stringInterpolation: StringInterpolation) { s = stringInterpolation.s }
    }
    init(localized: LocalizationValue) { self = localized.s }
}
