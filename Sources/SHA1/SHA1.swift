// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// An incremental SHA-1 hasher (FIPS 180-4), translated from `sha1_smol` 1.0.1.
///
/// SHA-1 is broken for collision resistance. Use it only where a protocol requires it,
/// such as the WebSocket handshake or Git object ids, never for security.
///
/// ```swift
/// var hasher = SHA1()
/// hasher.update(Array("The quick brown fox ".utf8))
/// hasher.update(Array("jumps over the lazy dog".utf8))
/// hasher.digest().description  // "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12"
/// ```
public struct SHA1: Sendable, Hashable {
    /// The length of a digest in bytes.
    public static let digestLength = 20

    private var state: State
    private var block: [UInt8]
    private var length: UInt64

    /// Creates a hasher with no input.
    public init() {
        state = .initial
        block = []
        block.reserveCapacity(64)
        length = 0
    }

    /// Creates a hasher that has already consumed `data`.
    public init(_ data: some Sequence<UInt8>) {
        self.init()
        update(Array(data))
    }

    /// Creates a hasher that has already consumed the UTF-8 bytes of `string`.
    public init(_ string: String) {
        self.init(string.utf8)
    }

    /// Returns the hasher to its initial state.
    public mutating func reset() {
        state = .initial
        block.removeAll(keepingCapacity: true)
        length = 0
    }

    /// Adds `data` to the hashed input.
    public mutating func update(_ data: some Collection<UInt8>) {
        var bytes = data[...]
        if !block.isEmpty {
            let take = min(64 - block.count, bytes.count)
            block.append(contentsOf: bytes.prefix(take))
            bytes = bytes.dropFirst(take)
            if block.count < 64 { return }
            state.process(block[...])
            length += 64
            block.removeAll(keepingCapacity: true)
        }
        let whole = bytes.count / 64 * 64
        if whole > 0 {
            let blocks = Array(bytes.prefix(whole))
            var offset = 0
            while offset < whole {
                state.process(blocks[offset..<offset + 64])
                offset += 64
            }
            length += UInt64(whole)
            bytes = bytes.dropFirst(whole)
        }
        block.append(contentsOf: bytes)
    }

    /// The digest of the input so far. The hasher can keep consuming input afterwards.
    public func digest() -> Digest {
        var state = self.state
        let bits = (length + UInt64(block.count)) &* 8
        var last = [UInt8](repeating: 0, count: 128)
        last.replaceSubrange(0..<block.count, with: block)
        last[block.count] = 0x80
        let end = block.count < 56 ? 64 : 128
        for i in 0..<8 {
            last[end - 1 - i] = UInt8(truncatingIfNeeded: bits >> (8 * UInt64(i)))
        }
        state.process(last[0..<64])
        if end == 128 { state.process(last[64..<128]) }
        return Digest(words: state.words)
    }

    /// The digest of the input so far, as 40 lowercase hex digits.
    public func hexDigest() -> String {
        digest().description
    }
}

extension SHA1 {
    struct State: Sendable, Hashable {
        var words: (UInt32, UInt32, UInt32, UInt32, UInt32)

        static let initial = State(words: (0x6745_2301, 0xefcd_ab89, 0x98ba_dcfe, 0x1032_5476, 0xc3d2_e1f0))

        static func == (a: State, b: State) -> Bool {
            a.words == b.words
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(words.0)
            hasher.combine(words.1)
            hasher.combine(words.2)
            hasher.combine(words.3)
            hasher.combine(words.4)
        }

        /// Processes one 64-byte block.
        mutating func process(_ block: ArraySlice<UInt8>) {
            var w = [UInt32](repeating: 0, count: 80)
            var i = block.startIndex
            for t in 0..<16 {
                w[t] = UInt32(block[i]) << 24 | UInt32(block[i + 1]) << 16
                    | UInt32(block[i + 2]) << 8 | UInt32(block[i + 3])
                i += 4
            }
            for t in 16..<80 {
                w[t] = (w[t - 3] ^ w[t - 8] ^ w[t - 14] ^ w[t - 16]).rotated(1)
            }
            var (a, b, c, d, e) = words
            for t in 0..<80 {
                let f: UInt32
                let k: UInt32
                switch t {
                case 0..<20: f = (b & c) | (~b & d); k = 0x5a82_7999
                case 20..<40: f = b ^ c ^ d; k = 0x6ed9_eba1
                case 40..<60: f = (b & c) | (b & d) | (c & d); k = 0x8f1b_bcdc
                default: f = b ^ c ^ d; k = 0xca62_c1d6
                }
                let temp = a.rotated(5) &+ f &+ e &+ k &+ w[t]
                e = d
                d = c
                c = b.rotated(30)
                b = a
                a = temp
            }
            words = (words.0 &+ a, words.1 &+ b, words.2 &+ c, words.3 &+ d, words.4 &+ e)
        }
    }
}

extension UInt32 {
    @inline(__always)
    fileprivate func rotated(_ n: UInt32) -> UInt32 {
        (self << n) | (self >> (32 - n))
    }
}
