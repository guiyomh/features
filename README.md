# Features

A collection of [Dev Container Features](https://containers.dev/implementors/features/): each one
adds a tool to a development container, on Debian, Ubuntu and Alpine, for `linux/amd64` and
`linux/arm64`.

## Features

<!-- features:start -->

| Feature | Description | Version | Reference |
|---|---|---|---|
| [fish](src/fish) ⚠️ deprecated | Deprecated: use ghcr.io/meaningful-ooo/devcontainer-features/fish:2 instead. Installs the fish shell, Fisher and, optionally, the Pure prompt. | 0.2.0 | `ghcr.io/guiyomh/features/fish:0` |
| [golangci-lint](src/golangci-lint) | Installs golangci-lint, a fast linters runner for Go, and configures the VS Code Go extension to use it. | 0.2.0 | `ghcr.io/guiyomh/features/golangci-lint:0` |
| [gomarkdoc](src/gomarkdoc) | Installs gomarkdoc, which generates Markdown documentation from Go code. | 0.2.0 | `ghcr.io/guiyomh/features/gomarkdoc:0` |
| [goreleaser](src/goreleaser) | Installs GoReleaser, to build and release Go projects. | 0.2.0 | `ghcr.io/guiyomh/features/goreleaser:0` |
| [gotestsum](src/gotestsum) | Installs gotestsum, a 'go test' runner with readable output and JUnit XML reports. | 0.2.0 | `ghcr.io/guiyomh/features/gotestsum:0` |
| [just](src/just) | Installs just, a handy way to save and run project-specific commands from a justfile, with its shell completions and, optionally, its language server. | 0.2.2 | `ghcr.io/guiyomh/features/just:0` |
| [mage](src/mage) | Installs Mage, a Make/rake-like build tool using Go. | 0.2.0 | `ghcr.io/guiyomh/features/mage:0` |
| [pact-go](src/pact-go) | Installs pact-go, for consumer-driven contract testing in Go with Pact, and the Pact FFI library it needs. | 0.2.0 | `ghcr.io/guiyomh/features/pact-go:0` |
| [vim](src/vim) | Installs the Vim editor from the distribution packages. | 0.0.2 | `ghcr.io/guiyomh/features/vim:0` |

<!-- features:end -->

Each feature's README lists its options. That README is generated at release time from its
`devcontainer-feature.json` and `NOTES.md`.

## Usage

Reference a feature in the `features` of your `devcontainer.json`, pinned to its major version:

```jsonc
{
    "image": "mcr.microsoft.com/devcontainers/base:debian",
    "features": {
        "ghcr.io/guiyomh/features/just:0": {
            "lspVersion": "latest"
        },
        "ghcr.io/guiyomh/features/golangci-lint:0": {
            "version": "2"
        }
    }
}
```

The `version` option of a feature sets the version of the **tool**: `latest`, a major or minor
prefix (`"2"`, `"1.64"`) or an exact version. The version of the **feature** goes in the reference
(`:0`). A string value instead of an object, such as `"ghcr.io/guiyomh/features/just": "1.40.0"`,
also sets the tool version, which is rarely what you want.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) to add a feature, test it and release it.

## License

[MIT](LICENSE)
