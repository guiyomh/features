### **IMPORTANT NOTE**
- **This Feature is deprecated, and will no longer receive any further updates/support.**

# fish (deprecated) (fish)

Deprecated: use ghcr.io/meaningful-ooo/devcontainer-features/fish:2 instead. Installs the fish shell, Fisher and, optionally, the Pure prompt.

## Example Usage

```json
"features": {
    "ghcr.io/guiyomh/features/fish:0": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| pure | Install Pure, a minimal and fast fish prompt. | boolean | true |

<!-- markdownlint-disable MD041 -->

## Deprecated

This feature is deprecated and no longer developed: use
[`ghcr.io/meaningful-ooo/devcontainer-features/fish:2`](https://github.com/meaningful-ooo/devcontainer-features/tree/main/src/fish)
instead. It still installs and is still tested, so existing dev containers keep working,
and it prints a deprecation warning during the build.

## Supported platforms

`linux/amd64` and `linux/arm64` platforms `debian`, `ubuntu` and `alpine`.

fish comes from the distribution packages (`apt` or `apk`).

## References

- fish: <https://fishshell.com>
- Fisher: <https://github.com/jorgebucaran/fisher>
- Pure: <https://github.com/pure-fish/pure>


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/guiyomh/features/blob/main/src/fish/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
