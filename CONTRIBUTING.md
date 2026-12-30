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

An optional [`.githooks/pre-commit`](.githooks/pre-commit) script runs `swift format lint --strict` on staged hand-written Swift index content before committing (generated files under `Sources/PetrelBluemoji/Generated/` are skipped automatically). Install the repository-local pre-commit hook with:

```bash
bash Scripts/install-hooks.sh
```

The installer only creates `.git/hooks/pre-commit` when `core.hooksPath` is unset and no repository-local `pre-commit` hook exists (repeated runs after automatic installation are idempotent). If `core.hooksPath` is configured or a repository-local `pre-commit` hook already exists, the installer leaves existing hooks, their permissions, and Git configuration untouched and prints manual chaining instructions.
