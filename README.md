# PetrelBluemoji

PetrelBluemoji adds Swift types and client methods for Bluemoji emoji packs, collections, stickers and feed reactions. Its Swift Package Manager product is `PetrelBluemoji` and supports iOS 18 and macOS 15 or later.

## Add Bluemoji to your app

Add `https://github.com/joshlacal/PetrelBluemoji.git` as a Swift package dependency and link the `PetrelBluemoji` product to your target. This revision uses Swift tools 6.4 and Petrel 3.x starting at 3.1.0. Earlier PetrelBluemoji 0.1.x releases support Petrel 1.x. If your app also declares Petrel, its version requirement must overlap that range. [Package manifest](Package.swift)

Import `PetrelBluemoji` where you call methods such as `client.blue.moji.packs.getPack(input:)`. Call `PetrelBluemojiLexicons.register()` once at startup before decoding core responses that may contain Bluemoji records. This lets Petrel decode those records as their generated Swift types. [API reference](https://joshlacal.github.io/PetrelBluemoji/documentation/petrelbluemoji/)

## Validate records and parameters

Constrained Bluemoji models, records, and XRPC parameter structs conform to `BluemojiValidatable`. Call `try value.validate()` before uploading payloads or rendering untrusted records to enforce schema `maxSize`, `accept` MIME patterns, UTF-8 `minLength`/`maxLength`, `maxGraphemes`, array lengths, and integer ranges without preventing `Codable` inspection of historical records.

## Update a schema

Edit the corresponding JSON file under `lexicons/blue/moji/`. With `Petrel` and `PetrelBluemoji` checked out as siblings, checkpoint the overlay and run the generator from the Petrel checkout:

```sh
python3 run.py --manifest ../PetrelBluemoji/manifests/petrel-bluemoji.json --language swift
```

Review the changes under `Sources/PetrelBluemoji/Generated/` (hand-written validation code lives under `Sources/PetrelBluemoji/Validation/` and is preserved across regenerations). The manifest lists the Bluemoji schemas to emit and the Petrel core schemas used to resolve references. [Generator manifest](manifests/petrel-bluemoji.json)

## Release notes (Unreleased)

### Added

- **Base64 `maxLength` bounds on `blue.moji.collection.transcodeAnimation`**: Added `maxLength` caps to `data` (`1_333_336`), `webp128` (`170_668`), and `webp512` (`682_668`), aligned with the RFC 4648 base64 expansion of the `original` (1,000,000 bytes), `blob_v1` (128,000 bytes), and `blob_sticker` (512,000 bytes) budgets.
- **Runtime validation layer (`Sources/PetrelBluemoji/Validation/`)**: Added `BluemojiValidatable`, `BluemojiValidationError`, and `BluemojiValidation` enforcing all 54 declared lexicon constraints (`maxSize`, `accept`, `minLength`, `maxLength`, `maxGraphemes`, `minimum`, `maximum`) across `blue.moji.collection.*`, `blue.moji.feed.*`, and `blue.moji.packs.*` types, plus runtime AT Protocol `DID` validation on `BlueMojiRichtextFacet.did` and `Handle` validation on `BlueMojiCollectionItem.OriginalCreator.handle` while preserving their existing `String` Swift field types for source compatibility with consumers such as `BluemojiKit`.
- **Schema-drift & validation unit tests**: Added `ValidationTests` and `LexiconSchemaDriftTests` covering DID/Handle validation, MIME wildcard matching, UTF-8 byte vs grapheme counting, boundary checks for all 54 constraints, string default consistency, and schema-drift verification.

### Fixed

- **Reconciled `blue.moji.collection.item` `fallbackText` and `#itemView` moderation labels**: Updated `lexicons/blue/moji/collection/item.json` (`#main` and `#itemView`, including `#itemView.labels`) and runtime validation on both `BlueMojiCollectionItem` and `BlueMojiCollectionItem.ItemView` to enforce `maxGraphemes: 1` and `maxLength: 64` UTF-8 bytes so the 3-byte single-grapheme default `"◌"` passes while oversized single-grapheme strings are rejected.

