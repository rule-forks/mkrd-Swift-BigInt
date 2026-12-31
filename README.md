# mkrd-Swift-BigInt

A fork of [mkrd/Swift-BigInt](https://github.com/mkrd/Swift-BigInt) 2.4.0: its API over rule.codes' packages. Not affiliated with mkrd.

The original is the work of mkrd, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Marcel Kröker's [Swift-BigInt](https://github.com/mkrd/Swift-BigInt) 2.4.0, the module `BigNumber` with `BInt` and `BDouble`, over rule.codes' [integer](https://github.com/rule-codes/integer).

Code that is written against the original builds against this package when its manifest changes the lines below. The module is still `BigNumber`, and the original's own tests pass against it.

| The original's name | What gives it here |
|---|---|
| Addition, subtraction, multiplication, division, powers, greatest common divisor, shifts and bit operations of whole numbers | `Integer` and `Integer.Natural` of integer |
| Text in a radix up to 36, conversion to and from bytes | integer; the original's signs, prefixes and case rules are kept here |
| Text in radix 37 to 62 | the original's alphabet, over integer's arithmetic |
| `BDouble`: its parts, rounding, decimal expansion and roots | the original's code, over integer's arithmetic |

As in the original, `words`, `bitWidth` and the bit operations read the magnitude: they are not two's complement. None of the arithmetic runs in constant time: do not use it on secrets.

```swift
// The original
.package(url: "https://github.com/mkrd/Swift-BigInt", from: "2.4.0")
.product(name: "BigNumber", package: "Swift-BigInt")

// This fork
.package(url: "https://github.com/rule-forks/mkrd-swift-bigint", branch: "main")
.product(name: "BigNumber", package: "mkrd-swift-bigint")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. A target that takes the original by the name `"BigNumber"` alone also changes to `.product(…)` as above.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/mkrd/Swift-BigInt.git --mirror https://github.com/rule-forks/mkrd-swift-bigint
```

This works for a dependency that writes `.product(name: "BigNumber", package: "Swift-BigInt")`. Without the mirror SwiftPM refuses two packages with the same module.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

No rule.codes package depends on this one.

`rule codes fork input` gives both packages the same inputs, made from a seed by `Tests/Same Input`, and finds the differences listed as inputs below and no other. In each of them the original gives a wrong result, does not end or crashes.

Two more cannot be given to both: the original's `trailingZeroBitCount` of zero never ends, here it is the bit width; `BDouble(Int.min)` ends the program there and is a value here.

## What differs from Swift-BigInt 2.4.0

- input `a negative number in quotientAndRemainder`: the original drops both signs, so -7 by 2 gives 3 and 1, although its own `/` and `%` give -3 and -1. Here all four agree, as `BinaryInteger` states.
- input `a zero with a sign`: the original makes a negative zero, for example from the text `-00`, from `BInt(-1) >> 1` or from `BDouble(0, over: -1)`. It is unequal to zero there. Here zero has no sign.
- input `a zero limb above the highest`: `BDouble(sign:numerator:denominator:)` with a zero word on top makes a value there that is unequal to the same number without it. Here both are one value.
- input `a negative shift count`: `<<` and `>>` with a negative count call each other until the program crashes. Here they shift the other way.
- input `a sign among the digits`: in radix 26 and below the original reads a sign at the start of a chunk of digits, so `--0` is a negative zero and a `+` further in gives a wrong number. Here the text is refused, as for any other place of a sign.
- input `the bytes of a negative number`: `getBytes()` never ends there. Here it gives the bytes of the magnitude.
- missing `Benchmarks.*`: the original's own benchmark program, a target that no product holds, so no user can import it. It reads internals of the original's engine.
- allocates `BigNumber.BInt.rawValue`: 1 against 0: a small number is held without heap memory, so the array of its limbs, which the original allocates when it makes the number, is made when it is read. Holding it ready would make `+=` and other arithmetic allocate more than the original.
- allocates `BigNumber.BDouble.init(_: BInt, over: BInt)`: 2 against 1: it reads the limbs of both numbers, and their arrays are made then, for the same cause.
- allocates `BigNumber.BInt.encode(to:)`: 11 against 10: it writes the array of the limbs, which is made when it is read, for the same cause.
- added `BInt.encode(to:)`: the original has it too, written by the compiler. The encoded form is the same.

## Notice

The names, the tests, the helpers in `Sources/MGTools` and the code of `BDouble` are Marcel Kröker's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the original keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
