// Swift-BigInt, by Marcel Kröker. Copyright (c) 2016 Blubyte. MIT, in LICENSE-MIT.
// Changed by rule.codes: the arithmetic is that of rule-codes/integer.

public typealias Limbs = [UInt64]
public typealias Limb = UInt64

public typealias Digits = [UInt64]
public typealias Digit = UInt64

public typealias Bytes = [UInt8]
public typealias Byte = UInt8

precedencegroup ExponentiationPrecedence {
    associativity: left
    higherThan: MultiplicationPrecedence
    lowerThan: BitwiseShiftPrecedence
}

infix operator ** : ExponentiationPrecedence
