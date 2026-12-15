# ietf-rfc-8018

Use this package to derive a key from a password with PBKDF2, the password-based key derivation function 2 of RFC 8018 (PKCS #5 v2.1). Pick an HMAC from ietf-rfc-2104, such as `IETF.RFC.`2104`.HMAC(.sha256)`, wrap it in `IETF.RFC.`8018`.PBKDF2`, and call `key(from:salt:iterations:length:)`.

## Laws

- Keys match the PBKDF2-HMAC-SHA-256 test vectors of RFC 7914 section 11.
- The pseudorandom function is the HMAC you give, keyed with the password. Any hash of ietf-rfc-2104 works, your own included.
- The key is `length` bytes long, and a shorter key is the prefix of a longer one for the same password, salt and iteration count. A length of zero gives no bytes.
- The iteration count must be at least one, and the length at most (2^32 - 1) times the hash's output length, as RFC 8018 section 5.2 requires. Otherwise the call traps.
