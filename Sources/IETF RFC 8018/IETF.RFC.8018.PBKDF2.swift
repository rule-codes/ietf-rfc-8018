extension IETF.RFC.`8018` {

    @frozen public struct PBKDF2: Sendable {

        public let hmac: IETF.RFC.`2104`.HMAC

        public init(_ hmac: IETF.RFC.`2104`.HMAC) {
            self.hmac = hmac
        }
    }
}

extension IETF.RFC.`8018`.PBKDF2 {

    public func key(
        from password: [UInt8],
        salt: [UInt8],
        iterations: Cardinal,
        length: Cardinal
    ) -> [UInt8] {
        precondition(iterations > .zero)
        let count = Int(bitPattern: iterations)
        let wanted = Int(bitPattern: length)
        let output = hmac.hash.outputLength
        let blocks = (wanted + output - 1) / output
        precondition(blocks <= Int(UInt32.max))
        var derived: [UInt8] = []
        derived.reserveCapacity(blocks * output)
        var input: [UInt8] = []
        input.reserveCapacity(salt.count + 4)
        for index in stride(from: 1, through: blocks, by: 1) {
            input.removeAll(keepingCapacity: true)
            input += salt
            for shift in [24, 16, 8, 0] {
                input.append(UInt8(truncatingIfNeeded: index >> shift))
            }
            var block = hmac.code(for: input, key: password)
            var sum = block
            for _ in 1..<count {
                block = hmac.code(for: block, key: password)
                for position in sum.indices {
                    sum[position] ^= block[position]
                }
            }
            derived += sum
        }
        derived.removeLast(derived.count - wanted)
        return derived
    }
}
