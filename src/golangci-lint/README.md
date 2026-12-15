
# golangci-lint (golangci-lint)

Installs golangci-lint, a fast linters runner for Go, and configures the VS Code Go extension to use it.

## Example Usage

```json
"features": {
    "ghcr.io/guiyomh/features/golangci-lint:0": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Version of golangci-lint to install: 'latest', a major or minor prefix (e.g. '2') or an exact version. | string | latest |

<!-- markdownlint-disable MD041 -->

## Supported platforms

`linux/amd64` and `linux/arm64` platforms `debian`, `ubuntu` and `alpine`.

## VS Code settings

The feature sets `go.lintTool` to `golangci-lint` and `go.lintFlags` to `["--fast-only"]`,
the flags of golangci-lint v2 (the default `latest` version). If you install v1
(`"version": "1"`), override `go.lintFlags` with `["--fast"]` in your `devcontainer.json`:
v1 does not know `--fast-only`, and v2 no longer has `--fast`.

## References

- golangci-lint: <https://golangci-lint.run/>


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/guiyomh/features/blob/main/src/golangci-lint/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
