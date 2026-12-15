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
    func `RFC 7914 section 11 PBKDF2-HMAC-SHA-256 with one iteration`() {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
        #expect(
            pbkdf2.key(from: Array("passwd".utf8), salt: Array("salt".utf8), iterations: 1, length: 64)
                == hex(
                    "55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc"
                        + "49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783"
                )
        )
    }

    @Test
    func `RFC 7914 section 11 PBKDF2-HMAC-SHA-256 with 80000 iterations`() {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
        #expect(
            pbkdf2.key(from: Array("Password".utf8), salt: Array("NaCl".utf8), iterations: 80000, length: 64)
                == hex(
                    "4ddcd8f60b98be21830cee5ef22701f9641a4418d04c0414aeff08876b34ab56"
                        + "a1d425a1225833549adb841b51c9b3176a272bdebba1d078478f62b397f33c8d"
                )
        )
    }

    @Test
    func `a shorter key is the prefix of a longer one`() {
        let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
        let long = pbkdf2.key(from: Array("passwd".utf8), salt: Array("salt".utf8), iterations: 1, length: 64)
        let short = pbkdf2.key(from: Array("passwd".utf8), salt: Array("salt".utf8), iterations: 1, length: 20)
        #expect(short == Array(long.prefix(20)))
        #expect(pbkdf2.key(from: Array("passwd".utf8), salt: Array("salt".utf8), iterations: 1, length: 0).isEmpty)
    }
}
