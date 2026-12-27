// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

internal import Foundation
internal import Integer

public struct BDouble:
    ExpressibleByIntegerLiteral,
    ExpressibleByFloatLiteral,
    CustomStringConvertible,
    SignedNumeric,
    Comparable,
    Hashable,
    Codable,
    Sendable
{

    public internal(set) var sign = Bool()
    public internal(set) var numerator = Limbs()
    public internal(set) var denominator = Limbs()
    public var magnitude: Double = 0.0

    public init?<T>(exactly source: T) where T: BinaryInteger {
        let i = BInt(source)
        self.init(i)
    }

    public init(_ src: BInt) {
        self.init(sign: src.sign, numerator: src.limbs, denominator: [1])
    }

    public init(sign: Bool, numerator: Limbs, denominator: Limbs) {
        precondition(
            !numerator.isEmpty && !Integer.Natural(limbs: denominator).isZero,
            "Denominator can't be zero and limbs can't be []"
        )

        self.sign = sign
        self.numerator = numerator
        self.denominator = denominator

        self.minimize()
    }

    public init(_ numerator: BInt, over denominator: BInt) {
        self.init(
            sign: numerator.sign != denominator.sign,
            numerator: numerator.limbs,
            denominator: denominator.limbs
        )
    }

    public init(_ numerator: Int, over denominator: Int) {
        self.init(
            sign: (numerator < 0) != (denominator < 0),
            numerator: [UInt64(numerator.magnitude)],
            denominator: [UInt64(denominator.magnitude)]
        )
    }

    public init?(_ numerator: String, over denominator: String) {
        if let n = BInt(numerator) {
            if let d = BInt(denominator) {
                self.init(n, over: d)
                return
            }
        }
        return nil
    }

    public init?(_ nStr: String) {
        if let bi = BInt(nStr) {
            self.init(bi, over: 1)
        } else {
            if let exp = nStr.firstIndex(of: "e")?.utf16Offset(in: nStr) {
                let pointIndex = nStr.firstIndex(of: ".")?.utf16Offset(in: nStr) ?? 0
                let originDen = String(Array(nStr)[pointIndex..<exp]).count - 1
                var beforeExp = String(Array(nStr)[..<exp].filter { $0 != "." })
                var afterExp = String(Array(nStr)[(exp + 1)...])
                var scNotationSign = false

                if let scNotationNeg = afterExp.firstIndex(of: "-")?.utf16Offset(in: afterExp) {
                    afterExp = String(Array(afterExp)[(scNotationNeg + 1)...])
                    scNotationSign = true
                }

                guard let shift = Int(afterExp) else { return nil }
                if scNotationSign {
                    let den = ["1"] + [Character](repeating: "0", count: shift + originDen)
                    self.init(beforeExp, over: String(den))
                } else {
                    let num = [Character](repeating: "0", count: shift)
                    let den = ["1"] + [Character](repeating: "0", count: originDen)
                    beforeExp += String(num)
                    self.init(beforeExp, over: String(den))
                }
                return
            }

            guard let io = nStr.firstIndex(of: ".") else { return nil }
            let beforePoint = String(nStr[..<io])
            let afterPoint = String(nStr[nStr.index(io, offsetBy: 1)...])

            if afterPoint == "0" {
                self.init(beforePoint, over: "1")
            } else {
                let den = ["1"] + [Character](repeating: "0", count: afterPoint.count)
                self.init(beforePoint + afterPoint, over: String(den))
            }
        }
    }

    public init?(_ nStr: String, radix: Int) {
        if radix == 10 {
            self.init(nStr)
            return
        }

        var useString = nStr
        if radix == 16 {
            if useString.hasPrefix("0x") {
                useString = String(nStr.dropFirst(2))
            }
        }

        if radix == 8 {
            if useString.hasPrefix("0o") {
                useString = String(nStr.dropFirst(2))
            }
        }

        if radix == 2 {
            if useString.hasPrefix("0b") {
                useString = String(nStr.dropFirst(2))
            }
        }

        let bint16 = BDouble(radix)

        var total = BDouble(0)
        var exp = BDouble(1)

        for c in useString.reversed() {
            guard let int = Int(String(c), radix: radix) else { return nil }
            total += BDouble(int) * exp
            exp *= bint16
        }

        self.init(String(describing: total))

    }

    public init(_ z: Int) {
        self.init(z, over: 1)
    }

    public init(_ d: Double) {
        guard let value = BDouble(String(d)) else { preconditionFailure("BDouble can't hold \(d)") }
        self = value
    }

    public init(integerLiteral value: Int) {
        self.init(value)
    }

    public init(floatLiteral value: Double) {
        self.init(value)
    }
    private var _precision: Int = BDouble.precision
}

public func abs(_ x: BDouble) -> BDouble {
    return BDouble(
        sign: false,
        numerator: x.numerator,
        denominator: x.denominator
    )
}

public func floor(_ base: BDouble) -> BInt {
    if base.isZero() {
        return BInt(0)
    }

    var (ans, rest) = abs(base).parted
    if base.isNegative() {
        ans = -ans
        if rest > 0.0 {
            ans -= BInt(1)
        }
    }

    return ans
}

public func ceil(_ base: BDouble) -> BInt {
    if base.isZero() {
        return BInt(0)
    }

    var (retVal, rest) = abs(base).parted
    if base.isNegative() {
        retVal = -retVal
    } else if rest > 0.0 {
        retVal += 1
    }

    return retVal
}

public func pow(_ base: BDouble, _ exp: Int) -> BDouble {
    return base ** exp
}

public func pow(_ base: BDouble, _ exp: BInt) -> BDouble {
    return base ** exp
}

public func pow(_ base: BDouble, _ exp: BDouble) -> BDouble {
    return base ** exp
}

public func min(_ lhs: BDouble, _ rhs: BDouble) -> BDouble {
    if lhs <= rhs {
        return lhs
    }
    return rhs
}

public func max(_ lhs: BDouble, _ rhs: BDouble) -> BDouble {
    if lhs >= rhs {
        return lhs
    }
    return rhs
}

public func mod(_ lhs: BDouble, _ rhs: BDouble) -> BDouble {
    precondition(!rhs.isZero(), "Right hand side cannot be zero")
    let inner_ceil: BDouble = -lhs / rhs
    let _ceil: BDouble = BDouble(ceil(inner_ceil))
    return lhs + (rhs * _ceil)
}

extension BDouble {

    public typealias Magnitude = Double

    public var description: String {
        return self.fractionDescription
    }

    public var fractionDescription: String {
        var res = (self.sign ? "-" : "")

        res.append(Integer.Natural(limbs: self.numerator).description)

        if self.denominator != [1] {
            res.append("/".appending(Integer.Natural(limbs: self.denominator).description))
        }

        return res
    }

    // WHY: a global the original lets any caller write, without a lock.
    nonisolated(unsafe) private static var _precision = 4
    public static var precision: Int
    {
        get {
            return unsafe _precision
        }
        set {
            var nv = newValue
            if nv < 0 {
                nv = 0
            }
            unsafe _precision = nv
        }
    }

    public var precision: Int
    {
        get {
            return _precision
        }
        set {
            var nv = newValue
            if nv < 0 {
                nv = 0
            }
            _precision = nv
        }
    }

    public var decimalDescription: String {
        return self.decimalExpansion(precisionAfterDecimalPoint: self.precision)
    }

    public func decimalExpansion(precisionAfterDecimalPoint precision: Int, rounded: Bool = true) -> String {
        var currentPrecision = precision

        if rounded {
            currentPrecision += 1
        }

        let quotient = self.scaled(by: currentPrecision)
        var res = quotient.description

        if rounded {
            var digits: [Int] = res.compactMap(\.wholeNumberValue)
            let carry: Int = digits.removeLast() >= 5 ? 1 : 0
            var counter: Int = digits.count - 1

            if carry == 1 {
                while counter >= 0 {
                    guard digits[counter] + 1 == 10 else {
                        digits[counter] += 1
                        break
                    }
                    digits[counter] = 0
                    counter -= 1
                }

                if counter == -1 {
                    digits.insert(1, at: 0)
                }
            }

            let digitsArray = digits.map { String($0) }
            res = digitsArray.joined()

            currentPrecision -= 1
            if res.isEmpty { res = "0" }
        }

        if currentPrecision <= res.count {
            res.insert(".", at: res.index(res.startIndex, offsetBy: res.count - currentPrecision))
            if res.hasPrefix(".") {
                res = "0" + res
            }
        } else {
            res = "0." + String(repeating: "0", count: currentPrecision - res.count) + res
        }

        if currentPrecision == 0 {
            res += "0"
        }

        return self.isNegative() && !quotient.isZero ? "-" + res : res
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.sign)
        hasher.combine(self.numerator)
        hasher.combine(self.denominator)
    }

    public var size: Int {
        return 1 + ((self.numerator.count + self.denominator.count) * MemoryLayout<Limb>.size * 8)
    }

    public var sizeDescription: String {
        let bits = Int64(self.size)

        if bits < 8_000 {
            return Self.tenths(bits, per: 8) + " b"
        }
        if bits < 8_000_000 {
            return Self.tenths(bits, per: 8_000) + " kb"
        }
        if bits < 8_000_000_000 {
            return Self.tenths(bits, per: 8_000_000) + " mb"
        }
        return Self.tenths(bits, per: 8_000_000_000) + " gb"
    }

    private static func tenths(_ bits: Int64, per unit: Int64) -> String {
        let tenths = (bits * 10 + unit / 2) / unit
        return "\(tenths / 10).\(tenths % 10)"
    }

    public func rawData() -> (sign: Bool, numerator: [UInt64], denominator: [UInt64]) {
        return (self.sign, self.numerator, self.denominator)
    }

    public func isPositive() -> Bool { return !self.sign }
    public func isNegative() -> Bool { return self.sign }
    public func isZero() -> Bool { return self.numerator == [0] }

    public mutating func minimize() {
        let numerator = Integer.Natural(limbs: self.numerator)
        if numerator.isZero {
            self.sign = false
            self.numerator = [0]
            self.denominator = [1]
            return
        }

        let denominator = Integer.Natural(limbs: self.denominator)
        let gcd = Integer.Natural.gcd(numerator, denominator)

        if gcd > .one {
            self.numerator = numerator.divided(into: gcd).quotient.limbs
            self.denominator = denominator.divided(into: gcd).quotient.limbs
        } else {
            if self.numerator.count > 1, self.numerator.last == 0 { self.numerator = numerator.limbs }
            if self.denominator.count > 1, self.denominator.last == 0 { self.denominator = denominator.limbs }
        }
    }

    private func scaled(by digits: Int) -> Integer.Natural {
        (Integer.Natural(limbs: self.numerator) * .ten(to: digits))
            .divided(into: Integer.Natural(limbs: self.denominator)).quotient
    }

    fileprivate var parted: (whole: BInt, rest: Double) {
        let digits = self.scaled(by: 3).description
        let offset = digits.count - 3
        let head = offset >= 0 ? String(digits.prefix(offset)) : ""
        guard let whole = BInt(head), let rest = Double("0." + digits.suffix(digits.count - offset)) else {
            preconditionFailure("BDouble can't round \(digits) thousandths")
        }
        return (whole, rest)
    }

    public func rounded() -> BInt {
        if self.isZero() {
            return BInt(0)
        }
        var (retVal, rest) = abs(self).parted

        if self.isNegative() {
            retVal = -retVal
            if rest > 0.5 {
                retVal -= BInt(1)
            }
        } else if rest > 0.5 {
            retVal += 1
        }

        return retVal
    }

    public func nthroot(_ root: Int) -> BDouble {
        return self ** BDouble(BInt(1), over: BInt(root))
    }

    public func squareRoot() -> BDouble {
        return self ** BDouble(BInt(1), over: BInt(2))
    }

    public static func + (lhs: BDouble, rhs: BDouble) -> BDouble {
        let ad = (Integer.Natural(limbs: lhs.numerator) * Integer.Natural(limbs: rhs.denominator)).limbs
        let bc = (Integer.Natural(limbs: rhs.numerator) * Integer.Natural(limbs: lhs.denominator)).limbs
        let bd = (Integer.Natural(limbs: lhs.denominator) * Integer.Natural(limbs: rhs.denominator)).limbs

        let resNumerator = BInt(sign: lhs.sign, limbs: ad) + BInt(sign: rhs.sign, limbs: bc)

        return BDouble(
            sign: resNumerator.sign && resNumerator.isNotZero(),
            numerator: resNumerator.limbs,
            denominator: bd
        )
    }

    public static func + (lhs: BDouble, rhs: Double) -> BDouble { return lhs + BDouble(rhs) }
    public static func + (lhs: Double, rhs: BDouble) -> BDouble { return BDouble(lhs) + rhs }
    public static func + (lhs: BDouble, rhs: BInt) -> BDouble { return lhs + BDouble(rhs) }
    public static func + (lhs: BInt, rhs: BDouble) -> BDouble { return BDouble(lhs) + rhs }

    public static func += (lhs: inout BDouble, rhs: BDouble) {
        let res = lhs + rhs
        lhs = res
    }

    public static func += (lhs: inout BDouble, rhs: Double) { lhs += BDouble(rhs) }

    public mutating func negate() {
        if !self.isZero() {
            self.sign = !self.sign
        }
    }

    public static prefix func - (n: BDouble) -> BDouble {
        var n = n
        n.negate()
        return n
    }

    public static func - (lhs: BDouble, rhs: BDouble) -> BDouble {
        return lhs + -rhs
    }
    public static func - (lhs: BDouble, rhs: Double) -> BDouble { return lhs - BDouble(rhs) }
    public static func - (lhs: Double, rhs: BDouble) -> BDouble { return BDouble(lhs) - rhs }
    public static func - (lhs: BDouble, rhs: BInt) -> BDouble { return lhs - BDouble(rhs) }
    public static func -= (lhs: inout BDouble, rhs: BDouble) {
        let res = lhs - rhs
        lhs = res
    }

    public static func -= (lhs: inout BDouble, rhs: Double) { lhs -= BDouble(rhs) }

    public static func * (lhs: BDouble, rhs: BDouble) -> BDouble {
        var res = BDouble(
            sign: lhs.sign != rhs.sign,
            numerator: (Integer.Natural(limbs: lhs.numerator) * Integer.Natural(limbs: rhs.numerator)).limbs,
            denominator: (Integer.Natural(limbs: lhs.denominator) * Integer.Natural(limbs: rhs.denominator)).limbs
        )

        if res.isZero() { res.sign = false }
        return res
    }
    public static func * (lhs: BDouble, rhs: Double) -> BDouble { return lhs * BDouble(rhs) }
    public static func * (lhs: Double, rhs: BDouble) -> BDouble { return BDouble(lhs) * rhs }
    public static func * (lhs: BDouble, rhs: BInt) -> BDouble { return lhs * BDouble(rhs) }
    public static func * (lhs: BInt, rhs: BDouble) -> BDouble { return BDouble(lhs) * rhs }

    public static func *= (lhs: inout BDouble, rhs: BDouble) {
        let res = lhs * rhs
        lhs = res
    }

    public static func *= (lhs: inout BDouble, rhs: Double) { lhs *= BDouble(rhs) }

    public static func ** (_ base: BDouble, _ exponent: Int) -> BDouble {
        if exponent == 0 {
            return BDouble(1)
        }
        if exponent == 1 {
            return base
        }
        if exponent < 0 {
            return BDouble(1) / (base ** -exponent)
        }

        return base * (base ** (exponent - 1))
    }

    public static func ** (_ base: BDouble, _ exponent: BInt) -> BDouble {
        if exponent == 0 {
            return BDouble(1)
        }
        if exponent == 1 {
            return base
        }
        if exponent < 0 {
            return BDouble(1) / (base ** -exponent)
        }

        return base * (base ** (exponent - 1))
    }

    public static func ** (_ base: BDouble, _ exponent: BDouble) -> BDouble {
        var count = base.precision

        if BInt(limbs: exponent.denominator) == BInt(1) {
            return base ** BInt(sign: exponent.sign, limbs: exponent.numerator)
        }

        if BInt(limbs: exponent.numerator) != BInt(1) {
            return (base ** BInt(sign: exponent.sign, limbs: exponent.numerator)) ** BDouble(sign: false, numerator: BDouble(1).numerator, denominator: exponent.denominator)
        }

        var previous = BDouble(1)
        var ans = previous
        let exp = BInt(sign: exponent.sign, limbs: exponent.denominator)
        let prec = BDouble(0.1) ** (abs(base.precision) + 1)

        while true {
            previous = ans

            let rlhs = BDouble(BInt(1), over: exp)
            let rrhs = ((exp - 1) * ans + (base / pow(ans, exp - 1)))
            ans = rlhs * rrhs

            if abs(ans - previous) < prec {
                break
            }

            count += 1
        }

        return ans
    }

    public static func / (lhs: BDouble, rhs: BDouble) -> BDouble {
        var res = BDouble(
            sign: lhs.sign != rhs.sign,
            numerator: (Integer.Natural(limbs: lhs.numerator) * Integer.Natural(limbs: rhs.denominator)).limbs,
            denominator: (Integer.Natural(limbs: lhs.denominator) * Integer.Natural(limbs: rhs.numerator)).limbs
        )

        if res.isZero() { res.sign = false }
        return res
    }
    public static func / (lhs: BDouble, rhs: Double) -> BDouble { return lhs / BDouble(rhs) }
    public static func / (lhs: BDouble, rhs: BInt) -> BDouble { return lhs / BDouble(rhs) }
    public static func / (lhs: Double, rhs: BDouble) -> BDouble { return BDouble(lhs) / rhs }

    public static func % (lhs: BDouble, rhs: BDouble) -> BDouble { return mod(lhs, rhs) }
    public static func % (lhs: BDouble, rhs: Double) -> BDouble { return mod(lhs, BDouble(rhs)) }
    public static func % (lhs: Double, rhs: BDouble) -> BDouble { return mod(BDouble(lhs), rhs) }

    public static func nearlyEqual(_ lhs: BDouble, _ rhs: BDouble, epsilon: Double = 0.00001) -> Bool {
        let absLhs = abs(lhs)
        let absRhs = abs(rhs)
        let diff = abs(lhs - rhs)

        if lhs == rhs {
            return true
        } else if diff <= epsilon {
            return true
        } else if lhs.isZero() || rhs.isZero() || diff < Double.leastNormalMagnitude {
            return diff < (epsilon * Double.leastNormalMagnitude)
        } else {
            return diff / min((absLhs + absRhs), BDouble(Double.greatestFiniteMagnitude)) < epsilon
        }
    }

    public static func == (lhs: BDouble, rhs: BDouble) -> Bool {
        if lhs.sign != rhs.sign { return false }
        if lhs.numerator != rhs.numerator { return false }
        if lhs.denominator != rhs.denominator { return false }

        return true
    }
    public static func == (lhs: BDouble, rhs: Double) -> Bool { return lhs == BDouble(rhs) }
    public static func == (lhs: Double, rhs: BDouble) -> Bool { return BDouble(lhs) == rhs }

    public static func != (lhs: BDouble, rhs: BDouble) -> Bool {
        return !(lhs == rhs)
    }
    public static func != (lhs: BDouble, rhs: Double) -> Bool { return lhs != BDouble(rhs) }
    public static func != (lhs: Double, rhs: BDouble) -> Bool { return BDouble(lhs) != rhs }

    public static func < (lhs: BDouble, rhs: BDouble) -> Bool {
        if lhs.sign != rhs.sign { return lhs.sign }

        let ad = (Integer.Natural(limbs: lhs.numerator) * Integer.Natural(limbs: rhs.denominator)).limbs
        let bc = (Integer.Natural(limbs: rhs.numerator) * Integer.Natural(limbs: lhs.denominator)).limbs

        if lhs.sign { return Integer.Natural(limbs: bc) < Integer.Natural(limbs: ad) }

        return Integer.Natural(limbs: ad) < Integer.Natural(limbs: bc)
    }
    public static func < (lhs: BDouble, rhs: Double) -> Bool { return lhs < BDouble(rhs) }
    public static func < (lhs: Double, rhs: BDouble) -> Bool { return BDouble(lhs) < rhs }

    public static func > (lhs: BDouble, rhs: BDouble) -> Bool { return rhs < lhs }
    public static func > (lhs: BDouble, rhs: Double) -> Bool { return lhs > BDouble(rhs) }
    public static func > (lhs: Double, rhs: BDouble) -> Bool { return BDouble(lhs) > rhs }

    public static func <= (lhs: BDouble, rhs: BDouble) -> Bool { return !(rhs < lhs) }
    public static func <= (lhs: BDouble, rhs: Double) -> Bool { return lhs <= BDouble(rhs) }
    public static func <= (lhs: Double, rhs: BDouble) -> Bool { return BDouble(lhs) <= rhs }

    public static func >= (lhs: BDouble, rhs: BDouble) -> Bool { return !(lhs < rhs) }
    public static func >= (lhs: BDouble, rhs: Double) -> Bool { return lhs >= BDouble(rhs) }
    public static func >= (lhs: Double, rhs: BDouble) -> Bool { return BDouble(lhs) >= rhs }
}
