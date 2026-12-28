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

An optional [`.githooks/pre-commit`](.githooks/pre-commit) script runs `swift format lint --strict` on staged hand-written Swift files before committing (generated files under `Sources/PetrelBluemoji/Generated/` are skipped automatically). Do not overwrite `core.hooksPath`, as that disables other active repository or machine-wide hooks.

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
