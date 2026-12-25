// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

internal import Integer

extension BInt {
    private init(negative: Bool, magnitude: Integer.Natural) {
        let value = Integer(magnitude)
        self.init(value: negative ? -value : value)
    }

    public static func << <T: BinaryInteger>(lhs: BInt, rhs: T) -> BInt {
        let magnitude = lhs.value.magnitude
        return BInt(negative: lhs.sign, magnitude: rhs < 0 ? magnitude >> rhs.magnitude : magnitude << rhs)
    }

    public static func <<= <T: BinaryInteger>(lhs: inout BInt, rhs: T) {
        lhs = lhs << rhs
    }

    public static func >> <T: BinaryInteger>(lhs: BInt, rhs: T) -> BInt {
        let magnitude = lhs.value.magnitude
        return BInt(negative: lhs.sign, magnitude: rhs < 0 ? magnitude << rhs.magnitude : magnitude >> rhs)
    }

    public static func >>= <T: BinaryInteger>(lhs: inout BInt, rhs: T) {
        lhs = lhs >> rhs
    }

    public static func & (lhs: BInt, rhs: BInt) -> BInt {
        BInt(negative: lhs.sign && rhs.sign, magnitude: lhs.value.magnitude & rhs.value.magnitude)
    }

    public static func &= (lhs: inout BInt, rhs: BInt) {
        lhs = lhs & rhs
    }

    public static func | (lhs: BInt, rhs: BInt) -> BInt {
        BInt(negative: lhs.sign || rhs.sign, magnitude: lhs.value.magnitude | rhs.value.magnitude)
    }

    public static func |= (lhs: inout BInt, rhs: BInt) {
        lhs = lhs | rhs
    }

    public static func ^ (lhs: BInt, rhs: BInt) -> BInt {
        BInt(negative: lhs.sign != rhs.sign, magnitude: lhs.value.magnitude ^ rhs.value.magnitude)
    }

    public static func ^= (lhs: inout BInt, rhs: BInt) {
        lhs = lhs ^ rhs
    }

    public static prefix func ~ (x: BInt) -> BInt {
        BInt(negative: !x.sign, magnitude: x.value.magnitude.flipped)
    }
}
