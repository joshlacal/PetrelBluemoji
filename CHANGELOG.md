# Changelog

All notable changes to `PetrelBluemoji` are documented in this file.

## Unreleased

### Added

- **Base64 `maxLength` bounds on `blue.moji.collection.transcodeAnimation`**: Added `maxLength` caps to `data` (`1_333_336`), `webp128` (`170_668`), and `webp512` (`682_668`), aligned with the RFC 4648 base64 expansion of the `original` (1,000,000 bytes), `blob_v1` (128,000 bytes), and `blob_sticker` (512,000 bytes) budgets.
- **Runtime validation layer (`Sources/PetrelBluemoji/Validation/`)**: Added `BluemojiValidatable`, `BluemojiValidationError`, and `BluemojiValidation` enforcing all 51 lexicon constraints (`maxSize`, `accept`, `minLength`, `maxLength`, `maxGraphemes`, `minimum`, `maximum`) across `blue.moji.collection.*`, `blue.moji.feed.*`, and `blue.moji.packs.*` types, plus runtime AT Protocol `DID` validation on `BlueMojiRichtextFacet.did` and `Handle` validation on `BlueMojiCollectionItem.OriginalCreator.handle` while preserving their existing `String` Swift field types for source compatibility with consumers such as `BluemojiKit`.
- **Schema-drift & validation unit tests**: Added `ValidationTests` and `LexiconSchemaDriftTests` covering DID/Handle validation, MIME wildcard matching, UTF-8 byte vs grapheme counting, boundary checks for all 51 constraints, string default consistency, and schema-drift verification.

### Fixed

- **Reconciled `blue.moji.collection.item.fallbackText` with its default `"◌"`**: Updated `lexicons/blue/moji/collection/item.json` and `BlueMojiCollectionItem.validate()` from `maxLength: 1` (1 UTF-8 byte) to `maxGraphemes: 1` so the schema's own 3-byte single-grapheme default `"◌"` passes validation.
