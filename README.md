# PetrelBluemoji

PetrelBluemoji adds Swift types and client methods for Bluemoji emoji packs, collections, stickers and feed reactions. Its Swift Package Manager product is `PetrelBluemoji` and supports iOS 18 and macOS 15 or later.

## Add Bluemoji to your app

Add `https://github.com/joshlacal/PetrelBluemoji.git` as a Swift package dependency and link the `PetrelBluemoji` product to your target. This revision uses Swift tools 6.4 and Petrel 3.x starting at 3.1.0. Earlier PetrelBluemoji 0.1.x releases support Petrel 1.x. If your app also declares Petrel, its version requirement must overlap that range. [Package manifest](Package.swift)

Import `PetrelBluemoji` where you call methods such as `client.blue.moji.packs.getPack(input:)`. Call `PetrelBluemojiLexicons.register()` once at startup before decoding core responses that may contain Bluemoji records. This lets Petrel decode those records as their generated Swift types. [API reference](https://joshlacal.github.io/PetrelBluemoji/documentation/petrelbluemoji/)

## Validate records and parameters

Constrained Bluemoji models, records, and XRPC parameter structs conform to `BluemojiValidatable`. Call `try value.validate()` before uploading payloads or rendering untrusted records to enforce schema `maxSize`, `accept` MIME patterns, UTF-8 `minLength`/`maxLength`, `maxGraphemes`, array lengths, and integer ranges without preventing `Codable` inspection of historical records.

## Update a schema

Edit the corresponding JSON file under `lexicons/blue/moji/`. With `Petrel` and `PetrelBluemoji` checked out as siblings, run the Swift lexicon generator from the Petrel checkout:

```sh
swift run --package-path SwiftGenerator petrel-gen-swift --manifest ../PetrelBluemoji/manifests/petrel-bluemoji.json
```

Review the changes under `Sources/PetrelBluemoji/Generated/` (hand-written validation code lives under `Sources/PetrelBluemoji/Validation/` and is preserved across regenerations). The manifest lists the Bluemoji schemas to emit and the Petrel core schemas used to resolve references. [Generator manifest](manifests/petrel-bluemoji.json)
