# ietf-rfc-8018

An independent implementation of IETF RFC 8018. Not affiliated with, endorsed by or certified by the IETF.

PBKDF2, RFC 8018

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Besides its own tests, this package is covered by the public test data of Wycheproof.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-8018", branch: "main")`
- `.product(name: "IETF RFC 8018", package: "ietf-rfc-8018")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 8018` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_8018

- `IETF.RFC.8018` (enum)
- `IETF.RFC.8018.Error` (enum)
- `IETF.RFC.8018.PBKDF2` (struct)

## Later documents

- Follows RFC 9879: Its section 4 says how PKCS #12 files use PBMAC1 with PBKDF2. The package derives keys with PBKDF2 and reads or writes neither PKCS #12 nor its parameters.
