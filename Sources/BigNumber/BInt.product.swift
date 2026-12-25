// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

internal import Integer

extension BInt {
    public static prefix func + (x: BInt) -> BInt {
        x
    }

    public static func += (lhs: inout BInt, rhs: BInt) {
        lhs.value += rhs.value
    }

    public static func + (lhs: BInt, rhs: BInt) -> BInt {
        BInt(value: lhs.value + rhs.value)
    }

    public static func + (lhs: Int, rhs: BInt) -> BInt { BInt(lhs) + rhs }
    public static func + (lhs: BInt, rhs: Int) -> BInt { lhs + BInt(rhs) }

    public static func += (lhs: inout Int, rhs: BInt) { lhs = (BInt(lhs) + rhs).fitted }
    public static func += (lhs: inout BInt, rhs: Int) { lhs += BInt(rhs) }

    public mutating func negate() {
        value = -value
    }

    public static prefix func - (n: BInt) -> BInt {
        BInt(value: -n.value)
    }

    public static func - (lhs: BInt, rhs: BInt) -> BInt {
        BInt(value: lhs.value - rhs.value)
    }

    public static func - (lhs: Int, rhs: BInt) -> BInt { BInt(lhs) - rhs }
    public static func - (lhs: BInt, rhs: Int) -> BInt { lhs - BInt(rhs) }

    public static func -= (lhs: inout BInt, rhs: BInt) { lhs.value -= rhs.value }
    public static func -= (lhs: inout Int, rhs: BInt) { lhs = (BInt(lhs) - rhs).fitted }
    public static func -= (lhs: inout BInt, rhs: Int) { lhs -= BInt(rhs) }

    public static func * (lhs: BInt, rhs: BInt) -> BInt {
        BInt(value: lhs.value * rhs.value)
    }

    public static func * (lhs: Int, rhs: BInt) -> BInt { BInt(lhs) * rhs }
    public static func * (lhs: BInt, rhs: Int) -> BInt { lhs * BInt(rhs) }

    public static func *= (lhs: inout BInt, rhs: BInt) { lhs = lhs * rhs }
    public static func *= (lhs: inout Int, rhs: BInt) { lhs = (BInt(lhs) * rhs).fitted }
    public static func *= (lhs: inout BInt, rhs: Int) { lhs = lhs * BInt(rhs) }

    public static func ** (lhs: BInt, rhs: Int) -> BInt {
        lhs ** BInt(rhs)
    }

    public static func ** (lhs: BInt, rhs: BInt) -> BInt {
        precondition(!rhs.sign, "BInts can't be exponentiated with exponents < 0")
        let base = lhs.value.magnitude
        let magnitude: Integer.Natural
        if let exponent = rhs.asInt() {
            magnitude = base.raised(to: exponent)
        } else {
            precondition(base <= .one, "The power is too large to hold")
            magnitude = base
        }
        let negative = lhs.sign && rhs.isOdd()
        return BInt(value: negative ? -Integer(magnitude) : Integer(magnitude))
    }

    public func factorial() -> BInt {
        precondition(!sign, "Can't calculate the factorial of an negative number")

        if isZero() {
            return BInt(1)
        }

        return BInt(value: Integer(Self.product(above: 0, through: UInt64(fitted))))
    }

    private static func product(above low: UInt64, through high: UInt64) -> Integer.Natural {
        if low >= high - 1 { return Integer.Natural(high) }
        let middle = (low + high) >> 1
        return product(above: low, through: middle) * product(above: middle, through: high)
    }

    public func quotientAndRemainder(dividingBy rhs: BInt) -> (quotient: BInt, remainder: BInt) {
        do throws(Integer.Error) {
            let result = try value.quotientAndRemainder(dividingBy: rhs.value)
            return (BInt(value: result.quotient), BInt(value: result.remainder))
        } catch {
            preconditionFailure("Division or Modulo by zero not allowed")
        }
    }

    public static func / (lhs: BInt, rhs: BInt) -> BInt {
        lhs.quotientAndRemainder(dividingBy: rhs).quotient
    }

    internal static func / (lhs: Int, rhs: BInt) -> BInt { BInt(lhs) / rhs }
    internal static func / (lhs: BInt, rhs: Int) -> BInt { lhs / BInt(rhs) }

    public static func /= (lhs: inout BInt, rhs: BInt) { lhs = lhs / rhs }
    internal static func /= (lhs: inout BInt, rhs: Int) { lhs = lhs / BInt(rhs) }

    public static func % (lhs: BInt, rhs: BInt) -> BInt {
        lhs.quotientAndRemainder(dividingBy: rhs).remainder
    }

    internal static func % (lhs: Int, rhs: BInt) -> BInt { BInt(lhs) % rhs }
    internal static func % (lhs: BInt, rhs: Int) -> BInt { lhs % BInt(rhs) }

    public static func %= (lhs: inout BInt, rhs: BInt) { lhs = lhs % rhs }
    internal static func %= (lhs: inout BInt, rhs: Int) { lhs = lhs % BInt(rhs) }
}
