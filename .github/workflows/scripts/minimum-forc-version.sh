#!/usr/bin/env bash

# Prints `version=<forc-version>` for the package in the given folder, where
# `<forc-version>` is the `forc-version` of its `Forc.toml`: the oldest `forc`
# that the package can be built with.
#
# Usage: minimum-forc-version.sh <package folder>

set -euo pipefail

manifest="$1/Forc.toml"
version="$(sed -n 's/^forc-version *= *"\(.*\)".*/\1/p' "$manifest")"

if [[ -z "$version" ]]; then
    echo "error: $manifest has no \`forc-version\`" >&2
    exit 1
fi

echo "version=$version"
