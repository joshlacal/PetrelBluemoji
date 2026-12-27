# Changelog

All notable changes to `PetrelBluemoji` are documented in this file.

## Unreleased

### Breaking Changes (SemVer: Minor while 0.x / Major for 1.x)

- **`BlueMojiRichtextFacet.did` changed from `String` to `DID`**: `lexicons/blue/moji/richtext/facet.json` now declares `"format": "did"` on `did`. Malformed DID values (such as path traversal strings or non-DIDs) are now rejected during JSON decoding.
  - **Migration note for consumers (e.g., `BluemojiKit`)**: Call sites that previously read `facet.did` as a `String` (such as `BluemojiKit/Sources/BluemojiKit/BluemojiFacet.swift`) should convert via `facet.did.didString()` (or `String(describing: facet.did)`), or adopt `DID` directly.
- **`BlueMojiCollectionItem.OriginalCreator.handle` changed from `String` to `Handle`**: `lexicons/blue/moji/collection/item.json` now declares `"format": "handle"` on `originalCreator.handle`. Malformed handles are now rejected during JSON decoding.
  - **Migration note**: Call sites reading `originalCreator.handle` as a `String` should use `originalCreator.handle.value` or `originalCreator.handle.wireValue`.

### Added

- **Base64 `maxLength` bounds on `blue.moji.collection.transcodeAnimation`**: Added `maxLength` caps to `data` (`1_333_336`), `webp128` (`170_668`), and `webp512` (`682_668`), aligned with the RFC 4648 base64 expansion of the `original` (1,000,000 bytes), `blob_v1` (128,000 bytes), and `blob_sticker` (512,000 bytes) budgets.
- **Runtime validation layer (`Sources/PetrelBluemoji/Validation/`)**: Added `BluemojiValidatable`, `BluemojiValidationError`, and `BluemojiValidation` enforcing all 51 lexicon constraints (`maxSize`, `accept`, `minLength`, `maxLength`, `maxGraphemes`, `minimum`, `maximum`) across `blue.moji.collection.*`, `blue.moji.feed.*`, and `blue.moji.packs.*` types.
- **Schema-drift & validation unit tests**: Added `ValidationTests` and `LexiconSchemaDriftTests` covering format decoding, MIME wildcard matching, UTF-8 byte vs grapheme counting, boundary checks for all 51 constraints, and schema-drift verification.
