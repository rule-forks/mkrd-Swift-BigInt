// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

internal import Integer

extension Integer.Natural {
    internal init(limbs: Limbs) {
        self.init(words: limbs)
    }

    internal var limbs: Limbs {
        isZero ? [0] : words(as: UInt64.self)
    }

    internal static func ten(to exponent: Int) -> Self {
        exponent < 0 ? Self(10 as UInt64) : Self(10 as UInt64).raised(to: exponent)
    }

    internal func raised(to exponent: Int) -> Self {
        do throws(Integer.Error) {
            return try power(exponent)
        } catch {
            preconditionFailure("Negative exponent")
        }
    }

    internal func divided(into divisor: Self) -> (quotient: Self, remainder: Self) {
        do throws(Integer.Error) {
            return try quotientAndRemainder(dividingBy: divisor)
        } catch {
            preconditionFailure("Division or Modulo by zero not allowed")
        }
    }

    internal var flipped: Self {
        do throws(Integer.Error) {
            return try ((Self.one << length) - .one) ^ self
        } catch {
            preconditionFailure("A power of two is at least one")
        }
    }
}
