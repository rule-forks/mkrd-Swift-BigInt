import BigNumber
import Foundation

/// A value as text, the zero without a sign: what a signed zero is has an input of its own.
func written(_ value: BInt) -> String {
    let text = value.description
    return text == "-0" ? "0" : text
}

func written(_ value: BDouble) -> String {
    let text = value.description
    return "\(text == "-0" ? "0" : text) p\(value.precision)"
}

struct Unreadable: Error {}

func read(_ text: String) throws -> BInt {
    guard let value = BInt(text) else { throw Unreadable() }
    return value
}

enum Operations {
    static func arithmetic(_ input: Input) throws -> String {
        let (a, b) = (try read(input.a), try read(input.b))
        var lines = [written(a + b), written(a - b), written(a * b), written(-a), written(a.magnitude)]
        if written(b) != "0" { lines += [written(a / b), written(a % b)] }
        lines += ["\(a == b) \(a != b) \(a < b) \(a <= b) \(a > b) \(a >= b)", written(a.signum())]
        lines += [written(a ** (input.a.count > 100 ? input.small % 3 : input.small)), "\(a.size) \(a.bitWidth) \(a.words)", a.sizeDescription]
        if written(a) != "0" { lines.append("\(a.trailingZeroBitCount)") }
        return lines.joined(separator: "\n")
    }

    static func division(_ input: Input) throws -> String {
        let (a, b) = (try read(input.dividend), try read(input.divisor))
        if written(b) == "0" { return "no divisor" }
        let result = a.quotientAndRemainder(dividingBy: b)
        return written(result.quotient) + " " + written(result.remainder)
    }

    static func bits(_ input: Input) throws -> String {
        let (a, b) = (try read(input.a), try read(input.b))
        var lines = [written(a & b), written(a | b), written(a ^ b), written(~a)]
        lines += [written(a << input.shift), written(a >> input.shift)]
        lines += [written(a << input.back), written(a >> input.back)]
        var shifted = a
        shifted <<= input.shift
        shifted >>= input.small
        lines.append(written(shifted))
        return lines.joined(separator: "\n")
    }

    static func text(_ input: Input) throws -> String {
        guard let value = BInt(input.text, radix: input.radix) else { return "nil" }
        return [written(value), value.asString(radix: input.radix), value.asString(radix: 16)]
            .map { $0 == "-0" ? "0" : $0 }.joined(separator: "\n")
    }

    static func numbers(_ input: Input) throws -> String {
        let a = try read(input.a)
        var lines = [written(BInt(bytes: input.bytes)), written(BInt(input.small).factorial())]
        lines.append(written(BInt(Double(input.shift) * 1.5)))
        lines.append(written(BInt(exactly: input.fraction.0)!))
        let form = a.rawValue
        lines.append("\(form.sign && form.limbs != [0]) \(form.limbs)")
        let decoded = try JSONDecoder().decode(BInt.self, from: JSONEncoder().encode(a))
        lines.append("\(decoded == a) \(decoded.hashValue == a.hashValue)")
        return lines.joined(separator: "\n")
    }

    static func exported(_ input: Input) throws -> String {
        "\(try read(input.exported).getBytes())"
    }

    static func fractions(_ input: Input) throws -> String {
        let x = BDouble(input.fraction.0, over: input.fraction.1)
        let parts = input.parts
        let y = BDouble(sign: parts.negative, numerator: parts.numerator, denominator: parts.denominator)
        var lines = [written(x), written(y), written(x + y), written(x - y), written(x * y), written(-x)]
        if !y.isZero() { lines += [written(x / y), written(x % y)] }
        lines += ["\(x == y) \(x < y) \(x <= y) \(x > y) \(x >= y)", written(abs(y))]
        lines += [written(min(x, y)), written(max(x, y)), written(x ** (input.small % 5))]
        lines += [written(y.rounded()), written(floor(y)), written(ceil(y))]
        lines += [y.decimalExpansion(precisionAfterDecimalPoint: input.precision)]
        lines += [y.decimalExpansion(precisionAfterDecimalPoint: input.precision, rounded: false)]
        var z = x
        z.precision = input.precision
        lines += [z.decimalDescription, "\(y.size) \(y.isNegative()) \(y.isZero())", y.sizeDescription]
        lines.append("\(BDouble.nearlyEqual(x, y))")
        let raw = y.rawData()
        lines.append("\(raw.sign && !y.isZero()) \(raw.numerator) \(raw.denominator)")
        let decoded = try JSONDecoder().decode(BDouble.self, from: JSONEncoder().encode(y))
        lines.append("\(decoded == y)")
        return lines.joined(separator: "\n")
    }

    static func decimals(_ input: Input) throws -> String {
        var lines: [String] = []
        if let value = BDouble(input.decimal) {
            lines += [written(value), value.decimalDescription]
        } else {
            lines.append("nil")
        }
        lines.append(written(BDouble(Double(input.fraction.0) / Double(input.fraction.1))))
        if input.text.count < 20, let value = BDouble(input.text, radix: 16) {
            lines.append(written(value))
        }
        let base = BDouble(abs(input.fraction.0) % 50 + 1)
        lines.append(written(base ** BDouble(1, over: 2)))
        return lines.joined(separator: "\n")
    }

    static func zero(_ input: Input) throws -> String {
        guard let value = BInt(input.signedZero) else { return "nil" }
        let over = BDouble(0, over: input.signedZero == "0" ? 1 : -1)
        return "\(value) \(value == BInt(0)) \(over) \(over == BDouble(0))"
    }
}
