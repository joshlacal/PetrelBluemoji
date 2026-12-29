# Contributing to PetrelBluemoji

## Formatting and lint

Hand-written Swift files use the toolchain-native `swift format` configuration in [`.swift-format`](.swift-format). Generated bindings under `Sources/PetrelBluemoji/Generated/` are excluded from formatting and lint checks.

To auto-format all hand-written Swift files recursively while excluding `Sources/PetrelBluemoji/Generated/`:

```bash
find Package.swift Sources Tests -name '*.swift' ! -path 'Sources/PetrelBluemoji/Generated/*' -print0 \
  | xargs -0 swift format format --in-place --configuration .swift-format
```

To run the same strict lint check as CI locally:

```bash
find Package.swift Sources Tests -name '*.swift' ! -path 'Sources/PetrelBluemoji/Generated/*' -print0 \
  | xargs -0 swift format lint --strict --configuration .swift-format
```

## Optional pre-commit hook

An optional [`.githooks/pre-commit`](.githooks/pre-commit) script runs `swift format lint --strict` on staged hand-written Swift index content before committing (generated files under `Sources/PetrelBluemoji/Generated/` are skipped automatically). Install or safely chain it with your existing hooks without overwriting `core.hooksPath`:

```bash
bash Scripts/install-hooks.sh
```

The installer detects any existing `core.hooksPath` or local `.git/hooks/pre-commit` hook, chains `.githooks/pre-commit` without overwriting it, and is safe to run multiple times.
