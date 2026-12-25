import BigNumber

extension Input {
    var positiveDivision: Input {
        var input = self
        input.dividend = String(dividend.drop { $0 == "-" })
        input.divisor = String(divisor.drop { $0 == "-" })
        return input
    }

    var unsignedZero: Input {
        var input = self
        input.signedZero = "0"
        for text in [\Input.a, \Input.b, \Input.dividend, \Input.divisor, \Input.text, \Input.exported] {
            let value = self[keyPath: text]
            if value.first == "-", value.dropFirst().allSatisfy({ $0 == "0" }) { input[keyPath: text] = "0" }
        }
        if parts.numerator.allSatisfy({ $0 == 0 }) { input.parts.negative = false }
        return input
    }

    var withoutInnerSigns: Input {
        var input = self
        let sign = text.first == "-" ? "-" : ""
        var rest = text.dropFirst(sign.count)
        // One `+` before the first digit is read on both sides.
        let plus = rest.first == "+" ? "+" : ""
        rest = rest.dropFirst(plus.count)
        input.text = sign + plus + rest.filter { $0 != "+" && $0 != "-" }
        return input
    }

    var forwardShift: Input {
        var input = self
        input.back = 0
        return input
    }

    var positiveExport: Input {
        var input = self
        input.exported = String(exported.drop { $0 == "-" })
        return input
    }

    var trimmedParts: Input {
        var input = self
        while input.parts.numerator.count > 1, input.parts.numerator.last == 0 { input.parts.numerator.removeLast() }
        while input.parts.denominator.count > 1, input.parts.denominator.last == 0 { input.parts.denominator.removeLast() }
        return input
    }
}

Same(
    make: Input.init,
    show: \.report,
    causes: [
        ("a negative number in quotientAndRemainder", { $0.positiveDivision }),
        ("a zero with a sign", { $0.unsignedZero }),
        ("a negative shift count", { $0.forwardShift }),
        ("a sign among the digits", { $0.withoutInnerSigns }),
        ("the bytes of a negative number", { $0.positiveExport }),
        ("a zero limb above the highest", { $0.trimmedParts }),
    ],
    operations: [
        ("arithmetic", Operations.arithmetic),
        ("quotientAndRemainder", Operations.division),
        ("bit operations", Operations.bits),
        ("text in a radix", Operations.text),
        ("other forms of a number", Operations.numbers),
        ("bytes", Operations.exported),
        ("fractions", Operations.fractions),
        ("decimal text", Operations.decimals),
        ("zero", Operations.zero),
    ]
).run()
