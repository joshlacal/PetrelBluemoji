# PetrelBluemoji

PetrelBluemoji adds Swift types and client methods for Bluemoji emoji packs, collections, stickers and feed reactions. Its Swift Package Manager product is `PetrelBluemoji` and supports iOS 18 and macOS 15 or later.

## Add Bluemoji to your app

Add `https://github.com/joshlacal/PetrelBluemoji.git` as a Swift package dependency and link the `PetrelBluemoji` product to your target. This revision uses Swift tools 6.4 and Petrel 3.x starting at 3.1.0. Earlier PetrelBluemoji 0.1.x releases support Petrel 1.x. If your app also declares Petrel, its version requirement must overlap that range. [Package manifest](Package.swift)

Import `PetrelBluemoji` where you call methods such as `client.blue.moji.packs.getPack(input:)`. Call `PetrelBluemojiLexicons.register()` once at startup before decoding core responses that may contain Bluemoji records. This lets Petrel decode those records as their generated Swift types. [API reference](https://joshlacal.github.io/PetrelBluemoji/documentation/petrelbluemoji/)

## Update a schema

Edit the corresponding JSON file under `lexicons/blue/moji/`. With `Petrel` and `PetrelBluemoji` checked out as siblings, checkpoint the overlay and run the generator from the Petrel checkout:

```sh
python3 run.py --manifest ../PetrelBluemoji/manifests/petrel-bluemoji.json --language swift
```

Review the changes under `Sources/PetrelBluemoji/Generated/`. The manifest lists the Bluemoji schemas to emit and the Petrel core schemas used to resolve references. [Generator manifest](manifests/petrel-bluemoji.json)

## Formatting and git hooks

To auto-format all hand-written Swift files recursively using `.swift-format` while excluding generated sources under `Sources/PetrelBluemoji/Generated/`:

```bash
find Package.swift Sources Tests -name '*.swift' ! -path 'Sources/PetrelBluemoji/Generated/*' -print0 \
  | xargs -0 swift format format --in-place --configuration .swift-format
```

To run the same strict lint check as CI locally:

```bash
find Package.swift Sources Tests -name '*.swift' ! -path 'Sources/PetrelBluemoji/Generated/*' -print0 \
  | xargs -0 swift format lint --strict --configuration .swift-format
```

### Optional pre-commit hook

An optional `.githooks/pre-commit` script runs `swift format lint --strict` on staged hand-written Swift files before committing (generated files under `Sources/PetrelBluemoji/Generated/` are skipped automatically). Do not overwrite `core.hooksPath`, as that disables other active repository or machine-wide hooks.

Instead, opt in by chaining `.githooks/pre-commit` from your existing `pre-commit` hook (for example `.git/hooks/pre-commit` or the `pre-commit` script in your active `core.hooksPath` directory):

```bash
"$(git rev-parse --show-toplevel)/.githooks/pre-commit"
```

If you do not have an existing `pre-commit` hook in this repository and do not use a global `core.hooksPath`, you can create an executable `.git/hooks/pre-commit` containing:

```bash
#!/usr/bin/env bash
set -euo pipefail
"$(git rev-parse --show-toplevel)/.githooks/pre-commit"
```
