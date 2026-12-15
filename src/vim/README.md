
# Vim (vim)

Installs the Vim editor from the distribution packages.

## Example Usage

```json
"features": {
    "ghcr.io/guiyomh/features/vim:0": {}
}
```



<!-- markdownlint-disable MD041 -->

## Supported platforms

`linux/amd64` and `linux/arm64` platforms `debian`, `ubuntu` and `alpine`.

Vim comes from the distribution packages (`apt` or `apk`), so its version is the one
of the base image's distribution: this feature has no `version` option.

## References

- Vim: <https://www.vim.org>


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/guiyomh/features/blob/main/src/vim/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
