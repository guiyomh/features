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
    shellcheck scripts/lib/*.sh src/*/*.sh test/*/*.sh

# copy scripts/lib/common.sh into every feature folder
sync-lib:
    for dir in src/*/; do cp scripts/lib/common.sh "$dir/common.sh"; done

# fail if a feature's common.sh differs from scripts/lib/common.sh
check-lib:
    for dir in src/*/; do cmp -s scripts/lib/common.sh "$dir/common.sh" || { echo "$dir/common.sh is out of date: run 'just sync-lib'"; exit 1; }; done

# run global test
global:
    devcontainer features test --global-scenarios-only .

# test the given feature
test feature image=default_image tag=default_tag: cleanup
    devcontainer features test \
        --features {{feature}} \
        --skip-scenarios \
        --base-image mcr.microsoft.com/devcontainers/{{image}}:{{tag}} .

cleanup:
    -docker rm -f $(docker ps -a -q)
    -docker image rm -f $(docker image ls -q)

exec-last:
    docker exec -ti $(docker ps -q | head -n 1) bash