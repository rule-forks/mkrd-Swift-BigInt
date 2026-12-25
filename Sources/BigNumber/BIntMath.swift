// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

internal import Integer

internal enum BIntMath {
}

extension BIntMath {
    internal static func gcd(_ a: BInt, _ b: BInt) -> BInt {
        let result = BInt(value: Integer(.gcd(a.value.magnitude, b.value.magnitude)))
        return a.isNegative() ? -result : result
    }

    internal static func gcdEuclid(_ a: BInt, _ b: BInt) -> BInt {
        gcd(a, b)
    }
}
