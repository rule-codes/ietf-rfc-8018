#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_8018
    import Testing

    extension Allocations {
        static let password: [UInt8] = [0x70, 0x61, 0x73, 0x73]
        static let salt: [UInt8] = [0x73, 0x61, 0x6C, 0x74]

        @Test
        func `PBKDF2.init(_:) keeps the HMAC it is given`() {
            // CEILING: the value holds its HMAC; nothing is allocated for it.
            Self.record("IETF.RFC.`8018`.PBKDF2.init(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`8018`.PBKDF2(.init(.sha256)))
            }
        }

        @Test
        func `PBKDF2.key(from:salt:iterations:length:) derives a key`() {
            // CEILING: the derived key, the block input, the running block and the sum are arrays, and the HMAC keeps one more.
            Self.record("IETF.RFC.`8018`.PBKDF2.key(from:salt:iterations:length:)", expected: 5) {
                let pbkdf2 = IETF.RFC.`8018`.PBKDF2(.init(.sha256))
                do throws(IETF.RFC.`8018`.Error) {
                    Benchmark.consume(try pbkdf2.key(from: Self.password, salt: Self.salt, iterations: 1, length: 32))
                } catch {}
            }
        }
    }
#endif
