import BigNumber

/// One input: the texts and numbers that the operations read.
struct Input {
    var a: String
    var b: String
    /// Only for `quotientAndRemainder`, whose signs the original drops.
    var dividend: String
    var divisor: String
    var radix: Int
    var text: String
    var shift: Int
    var small: Int
    /// A negative shift count, or none.
    var back: Int
    var bytes: [UInt8]
    /// Only for `getBytes`.
    var exported: String
    var parts: (negative: Bool, numerator: [UInt64], denominator: [UInt64])
    var fraction: (Int, Int)
    var decimal: String
    var precision: Int
    var signedZero: String
}

extension Input {
    static let alphabet = Array("0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ")

    static func digits(_ random: inout Random, radix: Int, count: Int) -> String {
        var text = ""
        for _ in 0..<count {
            text.append(alphabet[random.number(0...radix - 1)])
        }
        return text
    }

    /// A decimal number: mostly short, now and then of thousands of digits, often at a limb's edge.
    static func number(_ random: inout Random, negative: Int = 35) -> String {
        let sign = random.chance(negative) ? "-" : ""
        if random.chance(20) {
            return sign
                + random.pick([
                    "0", "1", "2", "3", "7", "9223372036854775807", "9223372036854775808",
                    "18446744073709551615", "18446744073709551616", "340282366920938463463374607431768211455",
                    "340282366920938463463374607431768211456", "1000000000000000000",
                ])
        }
        let count = random.number(0...299) == 0 ? random.number(500...2000) : random.number(1...80)
        return sign + digits(&random, radix: 10, count: count)
    }

    static func words(_ random: inout Random) -> [UInt64] {
        var words: [UInt64] = []
        for _ in 0..<random.number(1...4) {
            words.append(random.chance(20) ? random.pick([0, 1, UInt64.max]) : random.next())
        }
        return words
    }

    static func nonzero(_ words: [UInt64]) -> [UInt64] {
        words.allSatisfy { $0 == 0 } ? [1] : words
    }

    static func radixText(_ random: inout Random, radix: Int) -> String {
        var text = ""
        if random.chance(30) { text += "-" }
        if random.chance(5) { text += "+" }
        if random.chance(10) { text += random.pick(["0x", "0o", "0b"]) }
        text += digits(&random, radix: radix, count: random.number(1...(random.chance(5) ? 400 : 60)))
        if random.chance(8) {
            // A sign among the digits, or a character no radix holds.
            let at = text.index(text.startIndex, offsetBy: random.number(0...text.count))
            text.insert(contentsOf: random.pick(["+", "+", "-", " ", "_", "é", "!"]), at: at)
        }
        return text
    }

    static func decimalText(_ random: inout Random) -> String {
        var text = random.chance(40) ? "-" : ""
        text += digits(&random, radix: 10, count: random.number(1...20))
        if random.chance(70) { text += "." + digits(&random, radix: 10, count: random.number(1...12)) }
        if random.chance(20) { text += "e" + (random.chance(50) ? "-" : "") + String(random.number(0...12)) }
        if random.chance(5) { text = random.pick(["", ".", "-", "1.2.3", "abc", "1e", "e5"]) }
        return text
    }

    init(_ random: inout Random) {
        a = Self.number(&random)
        b = Self.number(&random)
        // Every input that differs runs again without each cause, so the causes that are easy to
        // reach are rare.
        dividend = Self.number(&random, negative: 2)
        divisor = Self.number(&random, negative: 2)
        radix = random.chance(30) ? random.pick([2, 8, 10, 16, 26, 27, 36, 37, 62]) : random.number(2...62)
        text = Self.radixText(&random, radix: radix)
        shift = random.number(0...200)
        small = random.number(0...12)
        // The original crashes on a negative count, and a crash costs time: they are rare.
        back = random.number(0...499) == 0 ? -random.number(1...100) : 0
        var bytes: [UInt8] = []
        for _ in 0..<random.number(0...40) { bytes.append(UInt8(truncatingIfNeeded: random.next())) }
        self.bytes = bytes
        // The original never returns from the bytes of a negative number, so one costs the whole time
        // limit of an input: they are rare.
        let magnitude = String(Self.number(&random).drop { $0 == "-" })
        exported = random.number(0...1999) == 0 ? "-" + magnitude : magnitude
        var denominator = Self.nonzero(Self.words(&random))
        var numerator = Self.words(&random)
        if random.chance(2) { numerator.append(0) }
        if random.chance(2) { denominator.append(0) }
        parts = (random.chance(40), numerator, denominator)
        fraction = (random.number(-10_000...10_000), random.number(1...10_000) * (random.chance(30) ? -1 : 1))
        decimal = Self.decimalText(&random)
        precision = random.number(0...30)
        signedZero = random.chance(3) ? random.pick(["-", "-0", "-00", "-000"]) : "0"
    }

    var report: String {
        """
        a \(a)
        b \(b)
        dividend \(dividend) divisor \(divisor)
        radix \(radix) text \(text)
        shift \(shift) back \(back) small \(small) bytes \(bytes) exported \(exported)
        parts \(parts)
        fraction \(fraction) decimal \(decimal) precision \(precision) zero \(signedZero)
        """
    }
}
