extension IETF.RFC.`8018` {

    public enum Error: Swift.Error, Hashable {

        case iterations

        case length(Cardinal)

        case hashOutputLength(Int)
    }
}
