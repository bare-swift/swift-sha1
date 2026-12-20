# swift-sha1

SHA-1 (FIPS 180-4) for Swift, translated from the Rust [`sha1_smol`](https://crates.io/crates/sha1_smol) crate (1.0.1). It's Sendable and Foundation-free.

SHA-1 is broken for collision resistance. Use it only where a protocol requires it, such as the WebSocket handshake or Git object ids, never for security.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem ([RFC-0051](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0051-websocket.md)).

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-sha1.git", from: "0.1.0")
```

```swift
.product(name: "SHA1", package: "swift-sha1")
```

## Usage

```swift
import SHA1

SHA1("abc").hexDigest()  // "a9993e364706816aba3e25717850c26c9cd0d89d"

var hasher = SHA1()
hasher.update(Array("The quick brown fox ".utf8))
hasher.update(Array("jumps over the lazy dog".utf8))
hasher.digest().bytes    // 20 bytes

let parsed = try SHA1.Digest(parsing: "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12")
```

## License

Apache 2.0 with LLVM exceptions. See [LICENSE](LICENSE).
