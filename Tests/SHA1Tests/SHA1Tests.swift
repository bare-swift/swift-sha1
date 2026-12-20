// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import SHA1
import Testing

/// Ported from `sha1_smol` 1.0.1 `src/lib.rs` (`mod tests` and `mod serde_tests`).
@Suite struct UpstreamTests {
    @Test func simple() {
        var m = SHA1()
        let tests = [
            ("The quick brown fox jumps over the lazy dog", "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12"),
            ("The quick brown fox jumps over the lazy cog", "de9f2c7fd25e1b3afad3e85a0bd17d9b100db4b3"),
            ("", "da39a3ee5e6b4b0d3255bfef95601890afd80709"),
            ("testing\n", "9801739daae44ec5293d4e1f53d3f4d2d426d91c"),
            ("xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
             "025ecbd5d70f8fb3c5457cd96bab13fda305dc59"),
            ("xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
             "4300320394f7ee239bcdce7d3b8bcee173a0cd5c"),
            ("xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
             "cef734ba81a024479e09eb5a75b6ddae62e6abf1"),
        ]
        for (s, h) in tests {
            m.reset()
            m.update(Array(s.utf8))
            let hh = m.digest().description
            #expect(hh.count == h.count)
            #expect(hh == h)
        }
    }

    @Test func shortcuts() {
        #expect(SHA1("The quick brown fox jumps over the lazy dog").digest().description
            == "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12")
        #expect(SHA1(Array("The quick brown fox jumps over the lazy dog".utf8)).digest().description
            == "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12")
        #expect(SHA1("The quick brown fox jumps over the lazy dog").hexDigest()
            == "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12")
    }

    @Test func multipleUpdates() {
        var m = SHA1()
        m.reset()
        m.update(Array("The quick brown ".utf8))
        m.update(Array("fox jumps over ".utf8))
        m.update(Array("the lazy dog".utf8))
        #expect(m.digest().description == "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12")
    }

    @Test func sha1Loop() {
        var m = SHA1()
        let s = Array("The quick brown fox jumps over the lazy dog.".utf8)
        for _ in 0..<3 {
            m.reset()
            for _ in 0..<1000 { m.update(s) }
            #expect(m.digest().description == "7ca27655f67fceaa78ed2e645a81c7f1d6e249d2")
        }
    }

    /// Upstream compares random input against OpenSSL. Without OpenSSL, this compares
    /// random chunking against hashing the same bytes in one call, with a seeded generator.
    @Test func sprayAndPray() {
        var rng = SplitMix64(seed: 0x5a1)
        var m = SHA1()
        for _ in 0..<20 {
            m.reset()
            var all: [UInt8] = []
            for _ in 0..<50 {
                let len = Int(rng.next() % 512)
                let bytes = (0..<len).map { _ in UInt8(truncatingIfNeeded: rng.next()) }
                m.update(bytes)
                all += bytes
            }
            #expect(m.digest() == SHA1(all).digest())
            #expect(m.digest().bytes.count == 20)
        }
    }

    @Test func parse() throws {
        let y = try SHA1.Digest(parsing: "2ef7bde608ce5404e97d5f042f95f89f1c232871")
        #expect(y.description == "2ef7bde608ce5404e97d5f042f95f89f1c232871")
        #expect(throws: SHA1Error.invalidDigest) { try SHA1.Digest(parsing: "asdfasdf") }
        #expect(SHA1Error.invalidDigest.description == "not a valid sha1 hash")
    }

    /// `test_to_json`: the serde form is the hex string, which is `description`.
    @Test func toJSONForm() {
        var s = SHA1()
        s.update(Array("Hello World!".utf8))
        #expect("\"\(s.digest())\"" == "\"2ef7bde608ce5404e97d5f042f95f89f1c232871\"")
    }

    /// `test_from_json`: the serde form parses with `init(parsing:)`.
    @Test func fromJSONForm() throws {
        let y = try SHA1.Digest(parsing: "2ef7bde608ce5404e97d5f042f95f89f1c232871")
        #expect(y.description == "2ef7bde608ce5404e97d5f042f95f89f1c232871")
    }
}

/// Added: FIPS 180 example vectors and edge cases of this port.
@Suite struct AddedTests {
    @Test func fipsVectors() {
        #expect(SHA1("abc").hexDigest() == "a9993e364706816aba3e25717850c26c9cd0d89d")
        #expect(SHA1("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq").hexDigest()
            == "84983e441c3bd26ebaae4aa1f95129e5e54670f1")
        var m = SHA1()
        let chunk = [UInt8](repeating: UInt8(ascii: "a"), count: 1000)
        for _ in 0..<1000 { m.update(chunk) }
        #expect(m.hexDigest() == "34aa973cd4c4daa4f61eeb2bdbad27316534016f")
    }

    /// Every length around the 55/56/64-byte padding boundaries, hashed one byte at a time
    /// and in one call.
    @Test func paddingBoundaries() {
        for n in 50...130 {
            let data = (0..<n).map { UInt8(truncatingIfNeeded: $0 &* 31) }
            var m = SHA1()
            for byte in data { m.update([byte]) }
            #expect(m.digest() == SHA1(data).digest())
        }
        #expect(SHA1(Array(repeating: UInt8(ascii: "a"), count: 64)).hexDigest()
            == "0098ba824b5c16427bd7a1122a5a442a25ec644d")
    }

    @Test func digestCanContinue() {
        var m = SHA1("The quick brown fox ")
        _ = m.digest()
        m.update(Array("jumps over the lazy dog".utf8))
        #expect(m.hexDigest() == "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12")
    }

    @Test func parsingIsCaseInsensitiveAndStrict() throws {
        let upper = try SHA1.Digest(parsing: "2EF7BDE608CE5404E97D5F042F95F89F1C232871")
        #expect(upper.description == "2ef7bde608ce5404e97d5f042f95f89f1c232871")
        #expect(throws: SHA1Error.invalidDigest) {
            try SHA1.Digest(parsing: "2ef7bde608ce5404e97d5f042f95f89f1c23287g")
        }
        #expect(throws: SHA1Error.invalidDigest) {
            try SHA1.Digest(parsing: "2ef7bde608ce5404e97d5f042f95f89f1c2328710")
        }
    }

    @Test func bytesAndOrdering() throws {
        let d = SHA1("").digest()
        #expect(d.bytes.prefix(4) == [0xda, 0x39, 0xa3, 0xee])
        #expect(d.debugDescription == "Digest { \"da39a3ee5e6b4b0d3255bfef95601890afd80709\" }")
        let low = try SHA1.Digest(parsing: String(repeating: "0", count: 40))
        #expect(low < d)
    }
}

/// A small seeded generator, so the random test is reproducible.
struct SplitMix64: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9e37_79b9_7f4a_7c15
        var z = state
        z = (z ^ (z >> 30)) &* 0xbf58_476d_1ce4_e5b9
        z = (z ^ (z >> 27)) &* 0x94d0_49bb_1331_11eb
        return z ^ (z >> 31)
    }
}
