# Contributing

## Feature lifecycle

A published feature stays on GHCR forever: `ghcr.io/guiyomh/features/<id>:<tag>` keeps
resolving for everyone who references it, even after its folder leaves `src/`. So a feature
is never just deleted: it is deprecated, renamed, or both, and republished one last time.

### Versioning

Each feature has its own semantic version in `src/<id>/devcontainer-feature.json`.

- **patch**: fix that changes nothing for users (script fix, internal refactoring);
- **minor**: new option, new platform, new default version of the tool;
- **major**: breaking change (option removed or renamed, behavior changed).

A change to `scripts/lib/` changes the published content of every feature: bump each one.
Releases only publish versions that are not on GHCR yet.

### Deprecate a feature

Example: `src/fish` (replaced by `ghcr.io/meaningful-ooo/devcontainer-features/fish:2`).

1. Keep the folder in `src/`, so that the feature stays published and tested.
2. In `devcontainer-feature.json`:
   - set `"deprecated": true`: VS Code and containers.dev flag the feature and hide it
     from their pickers;
   - add `(deprecated)` to `name`, and start `description` with what to use instead;
   - add `deprecated` to `keywords`;
   - bump the **minor** version.
3. Print a warning at the start of `main.sh`, naming the replacement.
4. Explain it at the top of `NOTES.md`, and update the list in the root `README.md`.
5. Release.

The feature then gets fixes only. To stop publishing it later, move `src/<id>` and
`test/<id>` to `archive/` (not published, not tested); already published versions remain
available.

### Rename a feature

The spec handles renames with `legacyIds`, within this namespace only
(`ghcr.io/guiyomh/features`):

1. Rename `src/<old-id>` to `src/<new-id>`, and `test/<old-id>` to `test/<new-id>`
   (`git mv`, to keep the history).
2. In `devcontainer-feature.json`:
   - set `"id": "<new-id>"`;
   - add `"legacyIds": ["<old-id>"]` (keep the older ones if it was renamed before);
   - bump the version, **continuing from the old one**: do not restart at `1.0.0`
     (the spec's rename procedure asks for it).
3. Update `FEATURE_ID` in `main.sh`, `documentationURL`, the NOTES and the root `README.md`.
4. Release: the feature is published under the new ID, and the old ID keeps resolving.
