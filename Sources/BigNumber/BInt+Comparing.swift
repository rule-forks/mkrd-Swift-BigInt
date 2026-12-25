// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

internal import Integer

extension BInt {
    public static func == (lhs: BInt, rhs: BInt) -> Bool {
        lhs.value == rhs.value
    }

    internal static func == <T: BinaryInteger>(lhs: BInt, rhs: T) -> Bool {
        if lhs.limbs.count != 1 { return false }
        if lhs.sign && rhs > 0 { return false }
        return lhs.limbs[0] == rhs.magnitude
    }

    internal static func == <T: BinaryInteger>(lhs: T, rhs: BInt) -> Bool { rhs == lhs }

    internal static func != (lhs: BInt, rhs: BInt) -> Bool {
        lhs.value != rhs.value
    }

    internal static func != <T: BinaryInteger>(lhs: BInt, rhs: T) -> Bool {
        if lhs.limbs.count != 1 { return true }
        if lhs.sign && rhs > 0 { return true }
        return lhs.limbs[0] != rhs.magnitude
    }

    internal static func != <T: BinaryInteger>(lhs: T, rhs: BInt) -> Bool { rhs != lhs }

    public static func < (lhs: BInt, rhs: BInt) -> Bool {
        lhs.value < rhs.value
    }

    internal static func < <T: BinaryInteger>(lhs: BInt, rhs: T) -> Bool {
        if lhs.sign != (rhs < 0) { return lhs.sign }

        if lhs.sign {
            if lhs.limbs.count != 1 { return true }
            return rhs < lhs.limbs[0]
        }
        if lhs.limbs.count != 1 { return false }
        return lhs.limbs[0] < rhs
    }

    internal static func < (lhs: Int, rhs: BInt) -> Bool { BInt(lhs) < rhs }
    internal static func < (lhs: BInt, rhs: Int) -> Bool { lhs < BInt(rhs) }

    public static func > (lhs: BInt, rhs: BInt) -> Bool { rhs < lhs }
    internal static func > (lhs: Int, rhs: BInt) -> Bool { BInt(lhs) > rhs }
    internal static func > (lhs: BInt, rhs: Int) -> Bool { lhs > BInt(rhs) }

    public static func <= (lhs: BInt, rhs: BInt) -> Bool { !(rhs < lhs) }
    internal static func <= (lhs: Int, rhs: BInt) -> Bool { !(rhs < BInt(lhs)) }
    internal static func <= (lhs: BInt, rhs: Int) -> Bool { !(BInt(rhs) < lhs) }

    public static func >= (lhs: BInt, rhs: BInt) -> Bool { !(lhs < rhs) }
    internal static func >= (lhs: Int, rhs: BInt) -> Bool { !(BInt(lhs) < rhs) }
    internal static func >= (lhs: BInt, rhs: Int) -> Bool { !(lhs < BInt(rhs)) }
}
