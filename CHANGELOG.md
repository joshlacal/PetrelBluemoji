# Changelog

## Unreleased

## 0.2.0 - 2026-12-29

- Support Petrel 4.x (`from: "4.0.0"`, Swift tools 6.4) with registered `blue.moji.*` records.
- Enable concrete SIMD JSON decoding and regenerate the Swift projection for binary-size optimization.
- Add runtime validation (`BluemojiValidatable`, `BluemojiValidationError`, `BluemojiValidation`) covering all 54 lexicon constraints, base64 `maxLength` bounds on `blue.moji.collection.transcodeAnimation`, unified moderation labels and `fallbackText` bounds across `blue.moji.*` lexicons, and schema-drift/round-trip test coverage.
- Fix batch URI encoding (`blue.moji.collection.getItems`) and pack `descriptionFacets` type.
- Publish static DocC documentation to GitHub Pages.
- Dual-license the package under MIT OR Apache-2.0 and add `SECURITY.md`, `CODEOWNERS`, `.spi.yml`, toolchain-native `swift format` linting, and SHA-pinned CI, release verification, and GitHub Release publishing workflows.

## 0.1.1 - 2026-07-18

- Extend core-owned `ATProtoClient.Blue` instead of redeclaring it.

## 0.1.0 - 2026-07-18

- Initial `PetrelBluemoji` Swift package overlay for `blue.moji.*` lexicons.
