// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

extension BInt {
    private enum CodingKeys: String, CodingKey {
        case sign
        case limbs
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let sign = try container.decode(Bool.self, forKey: .sign)
        let limbs = try container.decode(Limbs.self, forKey: .limbs)
        self.init(sign: sign, limbs: limbs.isEmpty ? [0] : limbs)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(sign, forKey: .sign)
        try container.encode(limbs, forKey: .limbs)
    }
}
