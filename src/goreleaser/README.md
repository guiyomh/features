
# GoReleaser (goreleaser)

Installs GoReleaser, to build and release Go projects.

## Example Usage

```json
"features": {
    "ghcr.io/guiyomh/features/goreleaser:0": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Version of GoReleaser to install: 'latest', a major or minor prefix (e.g. '2') or an exact version. | string | latest |

<!-- markdownlint-disable MD041 -->

## Supported platforms

`linux/amd64` and `linux/arm64` platforms `debian`, `ubuntu` and `alpine`.

## References

- goreleaser: <https://goreleaser.com/>


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/guiyomh/features/blob/main/src/goreleaser/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
