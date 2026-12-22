# Changelog

## 0.0.6 - 2026-12-22

- Share button layout and reuse SVG loaders and payment clients. Constrained layouts and larger text scales no longer overflow.
- Prevent overlapping checkouts, await asynchronous callbacks and release Google Pay listeners on completion or failure. Disposed buttons drop late results.
- Add optional `onError` callbacks for both buttons. Unsupported platforms report an error before opening native channels.
- Accept a separate Google Pay `countryCode`, validate tokenization settings and map `TransactionInfoStatus.statusPending` to `ESTIMATED`. Set the country explicitly for non-USD transactions.
- Support `pay` 3.3 and 4.x. The library requires Flutter 3.32 or later, matching the existing SVG dependency. The example uses `pay` 4, Java 17 and iOS 15.
- Use consistent totals and platform-specific checkout in the example. Exclude private keys and build files from the package archive.

## [0.0.5] - 2025-10-18
### Added
- Initial release of **Flutter Pay Buttons** plugin.
- Updated LICENSE file to Apache 2.0
- Updated source file headers to Apache 2.0
- Updated project metadata (YAML, package.json, etc.) to reflect new license
- Updated README badge to Apache 2.0
