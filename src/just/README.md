
# just (just)

Installs just, a handy way to save and run project-specific commands from a justfile, with its shell completions and, optionally, its language server.

## Example Usage

```json
"features": {
    "ghcr.io/guiyomh/features/just:0": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Version of just to install: 'latest', a major or minor prefix (e.g. '1') or an exact version. | string | latest |
| lspVersion | Install just-lsp, a language server for just: 'false' to skip, 'latest', a prefix or an exact version. | string | false |

<!-- markdownlint-disable MD041 -->

## Supported platforms

`linux/amd64` and `linux/arm64` platforms `debian`, `ubuntu` and `alpine`.

## References

- just: <https://just.systems>


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/guiyomh/features/blob/main/src/just/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
