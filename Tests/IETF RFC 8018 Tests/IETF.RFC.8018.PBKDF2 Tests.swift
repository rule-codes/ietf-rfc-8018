import IETF_RFC_8018
import Testing

enum `IETF.RFC.8018.PBKDF2 Tests` {}

extension `IETF.RFC.8018.PBKDF2 Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
    }
}

extension `IETF.RFC.8018.PBKDF2 Tests`.Test.Unit {

    @Test
    func `RFC 7914 section 11 PBKDF2-HMAC-SHA-256 with one iteration`() throws {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
        #expect(
            try pbkdf2.key(from: Array("passwd".utf8), salt: Array("salt".utf8), iterations: 1, length: 64)
                == hex(
                    "55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc"
                        + "49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783"
                )
        )
    }

    @Test
    func `RFC 7914 section 11 PBKDF2-HMAC-SHA-256 with 80000 iterations`() throws {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
        #expect(
            try pbkdf2.key(from: Array("Password".utf8), salt: Array("NaCl".utf8), iterations: 80000, length: 64)
                == hex(
                    "4ddcd8f60b98be21830cee5ef22701f9641a4418d04c0414aeff08876b34ab56"
                        + "a1d425a1225833549adb841b51c9b3176a272bdebba1d078478f62b397f33c8d"
                )
        )
    }

    @Test
    func `a shorter key is the prefix of a longer one`() throws {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
        let long = try pbkdf2.key(from: Array("passwd".utf8), salt: Array("salt".utf8), iterations: 1, length: 64)
        let short = try pbkdf2.key(from: Array("passwd".utf8), salt: Array("salt".utf8), iterations: 1, length: 20)
        #expect(short == Array(long.prefix(20)))
        #expect(try pbkdf2.key(from: Array("passwd".utf8), salt: Array("salt".utf8), iterations: 1, length: 0).isEmpty)
    }
}

extension `IETF.RFC.8018.PBKDF2 Tests`.Test {
    @Suite struct `Edge Case` {}
}

extension `IETF.RFC.8018.PBKDF2 Tests`.Test.`Edge Case` {

    @Test
    func `a key of no iterations is refused`() {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
        #expect(throws: IETF.RFC.`8018`.Error.iterations) {
            try pbkdf2.key(from: [1], salt: [2], iterations: 0, length: 32)
        }
    }

    @Test(.enabled(if: Int.bitWidth == 64))
    func `a key is at most 2^32 - 1 blocks long`() {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
        #expect(UInt64(pbkdf2.maximumLength) == 4_294_967_295 * 32)
        let longer = Cardinal(UInt(pbkdf2.maximumLength) + 1)
        for length in [longer, .max] {
            #expect(throws: IETF.RFC.`8018`.Error.length(length)) {
                try pbkdf2.key(from: [1], salt: [2], iterations: 1, length: length)
            }
        }
    }

    @Test
    func `the longest key of a hash with a very long output is the longest array`() throws {
        let longest = Cardinal(UInt(Int.max))
        let hash = try IETF.RFC.`2104`.Hash(blockLength: longest, outputLength: longest) { $0 }
        #expect(IETF.RFC.`8018`.PBKDF2(.init(hash)).maximumLength == .max)
    }

    @Test
    func `a hash that gives fewer bytes than it states is refused`() throws {
        let hash = try IETF.RFC.`2104`.Hash(blockLength: 64, outputLength: 32) { _ in [UInt8](repeating: 0, count: 16) }
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(hash))
        for length in [32, Cardinal(UInt(pbkdf2.maximumLength))] {
            #expect(throws: IETF.RFC.`8018`.Error.hashOutputLength(16)) {
                try pbkdf2.key(from: [1], salt: [2], iterations: 1, length: length)
            }
        }
    }

    @Test
    func `a hash that gives fewer bytes in a later iteration is refused`() throws {
        let hash = try IETF.RFC.`2104`.Hash(blockLength: 64, outputLength: 32) { bytes in
            let isOuter = bytes[0] == 0x5c
            let isLater = isOuter ? bytes[64] == 1 : bytes.count == 96
            return [UInt8](repeating: isLater ? 1 : 0, count: isOuter && isLater ? 16 : 32)
        }
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(hash))
        #expect(throws: Never.self) { try pbkdf2.key(from: [], salt: [2], iterations: 1, length: 32) }
        #expect(throws: IETF.RFC.`8018`.Error.hashOutputLength(16)) {
            try pbkdf2.key(from: [], salt: [2], iterations: 2, length: 32)
        }
    }
}

extension `IETF.RFC.8018.PBKDF2 Tests`.Test.Unit {

    static func check(_ test: Wycheproof.Test, with hash: IETF.RFC.`2104`.Hash) throws {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(hash))
        let derived = try pbkdf2.key(
            from: hex(test.password),
            salt: hex(test.salt),
            iterations: Cardinal(test.iterations),
            length: Cardinal(test.length)
        )
        #expect((derived == hex(test.output)) == (test.result == .valid))
    }

    @Test(arguments: Wycheproof.sha1)
    func `Wycheproof PBKDF2-HMAC-SHA-1 vectors`(_ test: Wycheproof.Test) throws {
        try Self.check(test, with: .sha1)
    }

    @Test(arguments: Wycheproof.sha256)
    func `Wycheproof PBKDF2-HMAC-SHA-256 vectors`(_ test: Wycheproof.Test) throws {
        try Self.check(test, with: .sha256)
    }

    @Test(arguments: Wycheproof.sha384)
    func `Wycheproof PBKDF2-HMAC-SHA-384 vectors`(_ test: Wycheproof.Test) throws {
        try Self.check(test, with: .sha384)
    }

    @Test(arguments: Wycheproof.sha512)
    func `Wycheproof PBKDF2-HMAC-SHA-512 vectors`(_ test: Wycheproof.Test) throws {
        try Self.check(test, with: .sha512)
    }
}
