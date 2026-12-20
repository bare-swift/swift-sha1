# ``SHA1``

SHA-1 (FIPS 180-4) for Swift, translated from the Rust `sha1_smol` crate.

## Overview

SHA-1 is broken for collision resistance. Use it only where a protocol requires it, such
as the WebSocket handshake (RFC 6455) or Git object ids, never to protect data.

```swift
import SHA1

SHA1("abc").hexDigest()  // "a9993e364706816aba3e25717850c26c9cd0d89d"

var hasher = SHA1()
hasher.update(Array("The quick brown fox ".utf8))
hasher.update(Array("jumps over the lazy dog".utf8))
let digest = hasher.digest()   // SHA1.Digest
digest.bytes                   // 20 bytes
```

## Topics

### Hashing

- ``SHA1/SHA1``
- ``SHA1/SHA1/Digest``

### Errors

- ``SHA1Error``
