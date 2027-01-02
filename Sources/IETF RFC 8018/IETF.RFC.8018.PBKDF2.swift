internal import CPU

extension IETF.RFC.`8018` {

    @frozen public struct PBKDF2 {

        public let hmac: IETF.RFC.`2104`.HMAC

        public init(_ hmac: IETF.RFC.`2104`.HMAC) {
            self.hmac = hmac
        }
    }
}

extension IETF.RFC.`8018`.PBKDF2 {

    public var maximumLength: Int {
        let output = UInt64(clamping: hmac.hash.outputLength)
        let length = UInt64(UInt32.max).multipliedReportingOverflow(by: output)
        return length.overflow ? .max : Int(clamping: length.partialValue)
    }

    public func key(
        from password: [UInt8],
        salt: [UInt8],
        iterations: Cardinal,
        length: Cardinal
    ) throws(IETF.RFC.`8018`.Error) -> [UInt8] {
        CPU.Secret.mark(password.span.bytes)
        let rounds = UInt(iterations)
        guard rounds > 0 else { throw .iterations }
        guard let wanted = Int(exactly: length), wanted <= maximumLength else { throw .length(length) }
        var derived: [UInt8] = []
        var input: [UInt8] = []
        input.reserveCapacity(salt.count + 4)
        var index: UInt32 = 1
        var missing = wanted
        while missing > 0 {
            input.removeAll(keepingCapacity: true)
            input += salt
            for shift in [24, 16, 8, 0] {
                input.append(UInt8(truncatingIfNeeded: index >> shift))
            }
            var block = hmac.code(for: input, key: password)
            CPU.Secret.mark(block.span.bytes)
            guard block.count == hmac.hash.outputLength else { throw .hashOutputLength(block.count) }
            derived.reserveCapacity(wanted)
            var sum = block
            for _ in 1..<rounds {
                block = hmac.code(for: block, key: password)
                CPU.Secret.mark(block.span.bytes)
                guard block.count == sum.count else { throw .hashOutputLength(block.count) }
                for position in sum.indices {
                    sum[position] ^= block[position]
                }
            }
            let part = sum.prefix(missing)
            derived += part
            missing -= part.count
            index &+= 1
        }
        return derived
    }
}

extension IETF.RFC.`8018`.PBKDF2: Swift.Hashable {}
