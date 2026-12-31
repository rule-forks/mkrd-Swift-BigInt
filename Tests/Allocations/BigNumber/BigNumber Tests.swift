#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import BigNumber
    import Foundation
    import Testing

    // The calls the counting tool cannot write: two need a coder, and two stop the run on the values it picks.
    extension Allocations {
        static let number = BInt(1_234_567_890)
        static let encoded = Data(#"{"sign":false,"limbs":[1234567890]}"#.utf8)

        @Test
        func `BInt.init(from:) decodes a number`() {
            Self.record("BInt.init(from:)", expected: 0) {
                Benchmark.consume(try? JSONDecoder().decode(BInt.self, from: Self.encoded))
            }
        }

        @Test
        func `BInt.encode(to:) encodes a number`() {
            Self.record("BInt.encode(to:)", expected: 0) {
                Benchmark.consume(try? JSONEncoder().encode(Self.number))
            }
        }

        @Test
        func `BInt.asString(radix:) writes a number in base 16`() {
            Self.record("BInt.asString(radix:)", expected: 1) {
                Benchmark.consume(Self.number.asString(radix: 16))
            }
        }

        @Test
        func `BDouble.init(_:radix:) reads a number in base 16`() {
            Self.record("BDouble.init(_:radix:)", expected: 0) {
                Benchmark.consume(BDouble("499602d2", radix: 16))
            }
        }
    }
#endif
