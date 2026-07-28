# Architecture

`create-project-system` is deliberately distributed as one self-contained Bash
artifact.

```text
interactive menus or flags
  → preset resolution
  → explicit flag overrides
  → validation
  → resolved plan
  → confirmation
  → embedded template rendering
  → safe destination writes
  → generated structure check
```

## Distribution

The repository root script is the release artifact. Users may clone the
repository or download the raw script. Keeping templates embedded means the raw
download is complete and cannot drift from a separate template bundle.

## Presets

Presets provide defaults, not locked bundles. Explicit flags override preset
values. The custom flow selects the same underlying values through guided
menus, so interactive and automated execution share one renderer.

## Safety boundary

The CLI validates the complete selection before writing, previews the resolved
plan, and refuses existing output unless `--force` is explicit. Dry-run and
cancellation exit before destination creation.

