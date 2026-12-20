# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md), this file records how the tests differ from upstream.

## Source: `sha1_smol` 1.0.1

All eight tests in `src/lib.rs` are ported in `UpstreamTests`.

Differences:
- **`spray_and_pray`** compares 20 rounds of 50 random updates against OpenSSL. There is no OpenSSL here, so the port compares the same random chunking against hashing all the bytes in one call, with a seeded generator (`SplitMix64`) so failures reproduce. The FIPS vectors in `AddedTests` check the algorithm itself.
- **`test_to_json`, `test_from_json`** need the `serde` feature. The serde form is the hex string, so the port checks `description` and `init(parsing:)` with the same values.
- **`test_parse`** checks `Error::description`; the port checks `SHA1Error.description`, with the same text.

Not ported:
- **`src/simd.rs`** is a portable stand-in for the SHA-1 CPU instructions (`sha1msg1`, `sha1rnds4`, …), used to schedule four rounds at a time. The port uses the plain FIPS 180-4 round loop, which gives the same digests; it has no tests of its own upstream.
- **`hexdigest` behind the `alloc` feature** is always available as `hexDigest()`.

## Added tests

`AddedTests`: the FIPS 180 vectors (`abc`, the 448-bit message, a million `a`), every length from 50 to 130 bytes fed one byte at a time, `digest()` followed by more input, case-insensitive and strict parsing, `bytes`, `debugDescription` and ordering.
