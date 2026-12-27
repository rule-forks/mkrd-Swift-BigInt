// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

internal import Foundation
internal import Integer

public struct BInt:
    SignedNumeric,
    BinaryInteger,
    ExpressibleByFloatLiteral,
    Codable,
    Sendable
{
    internal var value: Integer

    internal init(value: Integer) {
        self.value = value
    }

    internal init(limbs: Limbs) {
        precondition(!limbs.isEmpty, "BInt can't be initialized with limbs == []")
        self.value = Integer(Integer.Natural(limbs: limbs))
    }

    internal init(sign: Bool, limbs: Limbs) {
        self.init(limbs: limbs)
        if sign { value = -value }
    }

    internal init() {
        self.init(value: .zero)
    }

    public init(_ z: Int) {
        self.init(value: Integer(z))
    }

    public init(_ n: UInt) {
        self.init(value: Integer(n))
    }

    public init(integerLiteral value: Int) {
        self.init(value)
    }

    public init(floatLiteral value: Double) {
        self.init(sign: value < 0.0, limbs: [Limb(value)])
    }

    public init?<T>(exactly source: T) where T: BinaryInteger {
        if T.isSigned {
            guard let int = Int(exactly: source) else {
                return nil
            }
            self.init(int)
        } else {
            guard let int = UInt(exactly: source) else {
                return nil
            }
            self.init(int)
        }
    }

    public init<T>(_ source: T) where T: BinaryFloatingPoint {
        self.init(Int(source))
    }

    public init<T>(_ source: T) where T: BinaryInteger {
        if T.isSigned {
            self.init(Int(source))
        } else {
            self.init(UInt(source))
        }
    }

    public init<T>(clamping source: T) where T: BinaryInteger {
        self.init(source)
    }

    public init?<T>(exactly source: T) where T: BinaryFloatingPoint {
        self.init(source)
    }

    public init<T>(truncatingIfNeeded source: T) where T: BinaryInteger {
        self.init(source)
    }

    public init(bytes: Bytes) {
        self.init(value: Integer(Integer.Natural(bigEndian: bytes)))
    }
}

extension BInt {

    public typealias Magnitude = BInt
    public typealias Words = [UInt]

    public var magnitude: BInt {
        BInt(value: value.absolute)
    }

    public var words: BInt.Words {
        value.magnitude.isZero ? [0] : value.magnitude.words(as: UInt.self)
    }

    public var size: Int {
        1 + bitWidth
    }

    public var sizeDescription: String {
        typealias Storage = Measurement<UnitInformationStorage>
        let bytes = Storage(value: Double(size), unit: .bits).converted(to: .bytes)
        if bytes < Storage(value: 1, unit: .kilobytes) {
            return bytes.description
        }
        if bytes < Storage(value: 1, unit: .megabytes) {
            return bytes.converted(to: .kilobytes).description
        }
        if bytes < Storage(value: 1, unit: .gigabytes) {
            return bytes.converted(to: .megabytes).description
        }
        return bytes.converted(to: .gigabytes).description
    }

    public static var stringPrefixes: [Int: String] {
        get { unsafe prefixes }
        set { unsafe prefixes = newValue }
    }

    nonisolated(unsafe) private static var prefixes = [
        2: "0b",
        8: "0o",
        16: "0x",
    ]

    public var rawValue: (sign: Bool, limbs: [UInt64]) {
        (sign, limbs)
    }

    public static var isSigned: Bool {
        true
    }

    public var bitWidth: Int {
        max(1, (value.magnitude.length + UInt.bitWidth - 1) / UInt.bitWidth) * UInt.bitWidth
    }

    public func signum() -> BInt {
        if isZero() { return BInt(0) }
        return isPositive() ? BInt(1) : BInt(-1)
    }

    public var trailingZeroBitCount: Int {
        value.isZero ? bitWidth : value.magnitude.zeros.trailing
    }

    public func getBytes() -> Bytes {
        value.magnitude.bytes
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(value)
    }

    internal var sign: Bool { value.isNegative }
    internal var limbs: Limbs { value.magnitude.limbs }

    internal var fitted: Int {
        guard let value = asInt() else { preconditionFailure("BInt is too large for an Int") }
        return value
    }

    internal func asInt() -> Int? {
        value.exactly(Int.self)
    }

    internal func isPositive() -> Bool { !sign }
    internal func isNegative() -> Bool { sign }
    internal func isZero() -> Bool { value.isZero }
    internal func isNotZero() -> Bool { !value.isZero }
    internal func isOdd() -> Bool { value.isOdd }
    internal func isEven() -> Bool { !value.isOdd }
}
