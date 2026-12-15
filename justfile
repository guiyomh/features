#!/usr/bin/env -S just --justfile
# ^ A shebang isn't required, but allows a justfile to be executed
#   like a script, with `./justfile test`, for example.


default_image:="base"
# default tag for test recipe (ubuntu,debian,alpine)
default_tag:="debian"

default:
    @just --list

# lint shell scripts with ShellCheck (same check as CI)
lint:
    shellcheck scripts/*.sh scripts/lib/*.sh src/*/*.sh test/*/*.sh

# copy the shared files (scripts/lib/install.sh and common.sh) into every feature folder
sync-lib:
    for dir in src/*/; do cp scripts/lib/install.sh scripts/lib/common.sh "$dir"; done

# fail if a feature's install.sh or common.sh differs from scripts/lib/
check-lib:
    for dir in src/*/; do for f in install.sh common.sh; do cmp -s "scripts/lib/$f" "$dir$f" || { echo "$dir$f is out of date: run 'just sync-lib'"; exit 1; }; done; done

# install a feature twice in the same container (must succeed and leave rc files unchanged)
test-idempotence feature image="debian:stable-slim":
    scripts/test-idempotence.sh {{feature}} {{image}}

# run global test
global:
    devcontainer features test --global-scenarios-only .

# test the given feature
test feature image=default_image tag=default_tag: cleanup
    devcontainer features test \
        --features {{feature}} \
        --skip-scenarios \
        --base-image mcr.microsoft.com/devcontainers/{{image}}:{{tag}} .

# remove what `devcontainer features test` leaves behind: test containers
# (label devcontainer.is_test_run=true) and test images
# (vsc-<13-digit temp folder>-<hash>-features). Base images and the images of
# your real dev containers (vsc-<folder name>-...) stay in place.
cleanup:
    #!/usr/bin/env bash
    set -euo pipefail
    containers="$(docker ps -aq --filter label=devcontainer.is_test_run=true)"
    if [ -n "${containers}" ]; then
        docker rm -f ${containers} >/dev/null
    fi
    images="$(docker image ls --format '{{"{{"}}.Repository{{"}}"}}' | grep -E '^vsc-[0-9]{13}-[0-9a-f]{64}-features$' || true)"
    if [ -n "${images}" ]; then
        docker image rm ${images} >/dev/null
    fi
    echo "Removed $(printf '%s' "${containers}" | grep -c . || true) test container(s) and $(printf '%s' "${images}" | grep -c . || true) test image(s)"

exec-last:
    docker exec -ti $(docker ps -q | head -n 1) bash