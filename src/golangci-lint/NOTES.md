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
