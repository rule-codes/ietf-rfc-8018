import Byte
import Foundation
import IETF_RFC_2104
import IETF_RFC_8018
import Test_Differential
import Testing

@Suite(.timeLimit(.minutes(120)))
struct `IETF.RFC.8018 Differential Tests` {
    static let count = ProcessInfo.processInfo.environment["DIFFERENTIAL_INPUTS"].flatMap(UInt.init) ?? 10_000

    static let seed =
        ProcessInfo.processInfo.environment["DIFFERENTIAL_SEED"].flatMap(UInt64.init)
        ?? .random(in: .min ... .max)

    static let algorithms: [Test::Test.Differential.Libcrypto.Algorithm] = [.sha1, .sha256, .sha384, .sha512]

    struct Parts {
        var rest: ArraySlice<UInt8>

        init(_ input: [Byte]) {
            rest = input.map(\.bitPattern)[...]
        }

        mutating func number() -> Int {
            let high = Int(rest.popFirst() ?? 0)
            return high << 8 | Int(rest.popFirst() ?? 0)
        }

        mutating func take(upTo limit: Int) -> [UInt8] {
            let wanted = number()
            let part = rest.prefix(wanted % (min(limit, rest.count) + 1))
            rest = rest.dropFirst(part.count)
            return Array(part)
        }
    }

    static func bytes(_ values: [UInt8]) -> [Byte] {
        values.map { Byte(bitPattern: $0) }
    }

    @Test(arguments: algorithms)
    func `PBKDF2 is libcrypto's`(_ algorithm: Test::Test.Differential.Libcrypto.Algorithm) throws {
        let (hash, block): (IETF.RFC.`2104`.Hash, Int) =
            switch algorithm {
            case .sha1: (.sha1, 64)
            case .sha256: (.sha256, 64)
            case .sha384: (.sha384, 128)
            default: (.sha512, 128)
            }
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(IETF.RFC.`2104`.HMAC(hash))
        let reference = try Test::Test.Differential.Libcrypto.PBKDF2(algorithm)
        let split = { (input: [Byte]) -> (password: [UInt8], salt: [UInt8], iterations: Int, length: Int) in
            var parts = Parts(input)
            let iterations = parts.number() % 4 + 1
            let length = parts.number() % (3 * hash.outputLength) + 1
            let password = parts.take(upTo: 3 * block)
            return (password, Array(parts.rest), iterations, length)
        }
        print("PBKDF2 \(algorithm): \(Self.count) inputs, seed \(Self.seed)")
        try Test::Test.Differential.check(Test::Test.Property(count: Cardinal(Self.count), seed: Self.seed), block: Cardinal(UInt(block))) { input in
            let (password, salt, iterations, length) = split(input)
            do {
                return Self.bytes(
                    try pbkdf2.key(from: password, salt: salt, iterations: Cardinal(UInt(iterations)), length: Cardinal(UInt(length)))
                )
            } catch {
                return []
            }
        } against: { (input: [Byte]) throws(Test::Test.Differential.Libcrypto.Error) in
            let (password, salt, iterations, length) = split(input)
            return try reference(
                Self.bytes(password),
                salt: Self.bytes(salt),
                iterations: Cardinal(UInt(iterations)),
                length: Cardinal(UInt(length))
            )
        }
    }
}
