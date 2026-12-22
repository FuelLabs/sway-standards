#!/usr/bin/env bash

# Checks the `forc` versions that the repository states:
#
# - `fuel-toolchain.toml` names the `forc` that the repository is built and
#   tested with. CI installs that version.
# - Every standard has a `forc-version` in its `Forc.toml`, the oldest `forc`
#   that it can be built with, and it is not newer than the one above.
# - The README and the docs name the version of `fuel-toolchain.toml`.

set -euo pipefail

status=0

error() {
    echo "error: $*" >&2
    status=1
}

toolchain_forc="$(sed -n 's/^forc *= *"\(.*\)".*/\1/p' fuel-toolchain.toml)"

if [[ -z "$toolchain_forc" ]]; then
    echo "error: fuel-toolchain.toml does not name a \`forc\` version" >&2
    exit 1
fi

for manifest in standards/*/Forc.toml; do
    minimum="$(sed -n 's/^forc-version *= *"\(.*\)".*/\1/p' "$manifest")"
    if [[ -z "$minimum" ]]; then
        error "$manifest has no \`forc-version\`"
    elif [[ "$(printf '%s\n%s\n' "$minimum" "$toolchain_forc" | sort -V | tail -n 1)" != "$toolchain_forc" ]]; then
        error "$manifest: \`forc-version\` is $minimum, which is newer than the $toolchain_forc of fuel-toolchain.toml"
    fi
done

# The places in the documentation that name the version that the repository is
# built with. Each of them must name the version of `fuel-toolchain.toml`.
check_documented_version() {
    local file="$1" pattern="$2" found=0 line version

    while IFS=: read -r line version; do
        found=1
        if [[ "$version" != "$toolchain_forc" ]]; then
            error "$file:$line: names forc $version, but fuel-toolchain.toml has $toolchain_forc"
        fi
    done < <(grep -n -o "$pattern" "$file" | sed 's/^\([0-9]*\):.*[^0-9.]\([0-9][0-9.]*[0-9]\)$/\1:\2/')

    if [[ "$found" -eq 0 ]]; then
        error "$file: found no forc version matching '$pattern'"
    fi
}

check_documented_version README.md 'crates\.io/crates/forc/[0-9.]*[0-9]'
check_documented_version README.md 'badge/forc-v[0-9.]*[0-9]'
check_documented_version README.md 'built against `forc v[0-9.]*[0-9]'
check_documented_version docs/src/index.md 'built against `forc v[0-9.]*[0-9]'

if [[ "$status" -eq 0 ]]; then
    echo "The repository is built with forc $toolchain_forc, and every standard states its minimum forc."
fi

exit "$status"
