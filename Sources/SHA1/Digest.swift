// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension SHA1 {
    /// A 160-bit SHA-1 digest.
    ///
    /// Its `description` is 40 lowercase hex digits, and ``init(parsing:)`` reads them back.
    public struct Digest: Sendable, Hashable, Comparable, CustomStringConvertible,
        CustomDebugStringConvertible
    {
        private var a: UInt32, b: UInt32, c: UInt32, d: UInt32, e: UInt32

        init(words: (UInt32, UInt32, UInt32, UInt32, UInt32)) {
            (a, b, c, d, e) = words
        }

        /// Parses 40 hex digits, in either case.
        public init(parsing string: some StringProtocol) throws(SHA1Error) {
            let utf8 = Array(string.utf8)
            guard utf8.count == 40 else { throw .invalidDigest }
            var words: [UInt32] = []
            for start in stride(from: 0, to: 40, by: 8) {
                var word: UInt32 = 0
                for byte in utf8[start..<start + 8] {
                    guard let nibble = Self.nibble(byte) else { throw .invalidDigest }
                    word = word << 4 | UInt32(nibble)
                }
                words.append(word)
            }
            self.init(words: (words[0], words[1], words[2], words[3], words[4]))
        }

        /// The digest as 20 big-endian bytes.
        public var bytes: [UInt8] {
            var out: [UInt8] = []
            out.reserveCapacity(SHA1.digestLength)
            for word in [a, b, c, d, e] {
                out.append(UInt8(truncatingIfNeeded: word >> 24))
                out.append(UInt8(truncatingIfNeeded: word >> 16))
                out.append(UInt8(truncatingIfNeeded: word >> 8))
                out.append(UInt8(truncatingIfNeeded: word))
            }
            return out
        }

        /// 40 lowercase hex digits.
        public var description: String {
            let digits = Array("0123456789abcdef".utf8)
            var out: [UInt8] = []
            out.reserveCapacity(40)
            for byte in bytes {
                out.append(digits[Int(byte >> 4)])
                out.append(digits[Int(byte & 0xf)])
            }
            return String(decoding: out, as: UTF8.self)
        }

        public var debugDescription: String {
            "Digest { \"\(description)\" }"
        }

        public static func < (lhs: Digest, rhs: Digest) -> Bool {
            (lhs.a, lhs.b, lhs.c, lhs.d, lhs.e) < (rhs.a, rhs.b, rhs.c, rhs.d, rhs.e)
        }

        private static func nibble(_ byte: UInt8) -> UInt8? {
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): byte - UInt8(ascii: "0")
            case UInt8(ascii: "a")...UInt8(ascii: "f"): byte - UInt8(ascii: "a") + 10
            case UInt8(ascii: "A")...UInt8(ascii: "F"): byte - UInt8(ascii: "A") + 10
            default: nil
            }
        }
    }
}

/// Errors from this package.
///
/// Not frozen: new cases may be added in a minor release, so a `switch` over it needs a
/// `default:` case.
public enum SHA1Error: Error, Sendable, Hashable, CustomStringConvertible {
    /// The string is not 40 hex digits.
    case invalidDigest

    public var description: String {
        switch self {
        case .invalidDigest: "not a valid sha1 hash"
        }
    }
}
