# Changelog

All notable changes to this package are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the package uses [Semantic Versioning](https://semver.org/).

## [0.1.0] - 2026-12-20

### Added

- `SHA1`, an incremental hasher: `init()`, `init(_:)` for bytes or a string, `update(_:)`, `reset()`, `digest()` and `hexDigest()`. A port of `sha1_smol` 1.0.1.
- `SHA1.Digest`: `bytes`, a hex `description`, `init(parsing:)`, `Hashable` and `Comparable`.
- `SHA1Error`, a non-frozen error enum.
