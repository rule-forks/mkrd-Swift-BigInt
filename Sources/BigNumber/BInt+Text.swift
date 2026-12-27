// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

internal import Integer

private let alphabet: [Character] = Array("0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ")

extension BInt {
    public init?(_ number: String, radix: Int = 10) {
        guard radix >= 2 else { return nil }
        var text = Substring(number)

        let negative = text.hasPrefix("-")
        if negative { text.removeFirst() }
        if let prefix = Self.stringPrefixes[radix], text.hasPrefix(prefix) {
            text.removeFirst(prefix.count)
        }
        if radix <= 26, text.hasPrefix("+"), text.count > 1 { text.removeFirst() }

        var digits: [Int] = []
        digits.reserveCapacity(text.utf8.count)
        for character in text {
            let digit =
                radix <= 26
                ? Int(String(character), radix: radix)
                : alphabet.firstIndex(of: character)
            guard let digit, digit >= 0, digit < radix else { return nil }
            digits.append(digit)
        }

        var magnitude = Integer.Natural.zero
        if radix <= 36 {
            if !digits.isEmpty {
                guard let parsed = Integer.Natural(text.lowercased(), radix: radix) else { return nil }
                magnitude = parsed
            }
        } else {
            for digit in digits {
                magnitude = magnitude * Integer.Natural(UInt(radix)) + Integer.Natural(UInt(digit))
            }
        }
        self.init(value: negative ? -Integer(magnitude) : Integer(magnitude))
    }

    public var description: String {
        value.description
    }

    public func asString(radix: Int) -> String {
        if value.isZero { return "0" }
        precondition(radix >= 2, "BInt.asString: Base too small, should be between 2 and 62")
        if radix <= 36, let text = value.description(radix: radix) { return text }

        let divisor = Integer.Natural(UInt(radix))
        var rest = value.magnitude
        var reversed: [Character] = []
        while !rest.isZero {
            let step = rest.divided(into: divisor)
            reversed.append(alphabet[Int(step.remainder.limbs[0])])
            rest = step.quotient
        }
        return (sign ? "-" : "") + String(reversed.reversed())
    }
}
