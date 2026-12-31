#!/usr/bin/env bash
set -euo pipefail

hugo_version=$(<.hugo-version)

case "$(uname -sm)" in
    'Linux x86_64')
        checksum=(sha256sum)
        hugo_file=hugo_${hugo_version}_linux-amd64.tar.gz
        hugo_sha256=39c0e752107a8c38249cc44d5202c702b449a691619f977c4d011bec052c8d02
        ;;
    'Darwin arm64')
        checksum=(shasum -a 256)
        hugo_file=hugo_${hugo_version}_darwin-universal.pkg
        hugo_sha256=c822d34d40f5bb0c81e47aff7d720d12824a4df3245689312f50be4eb135103a
        ;;
    *) echo 'Expected Linux x86_64 or macOS arm64' >&2; exit 1 ;;
esac

tools=$(mktemp -d)
trap 'rm -rf "$tools"' EXIT
(
    cd "$tools"
    curl -qfsSL --retry 3 --proto '=https' -O \
        "https://github.com/gohugoio/hugo/releases/download/v$hugo_version/$hugo_file"
    printf "%s  %s\n" "$hugo_sha256" "$hugo_file" | "${checksum[@]}" -c -

    case "$hugo_file" in
        *.pkg) pkgutil --expand-full "$hugo_file" pkg; mv pkg/Payload/hugo . ;;
        *) tar xzf "$hugo_file" hugo ;;
    esac
)

# Do not inherit an environment-specific Hugo configuration from Pages.
env -i HOME="$tools" PATH=/usr/bin:/bin "$tools/hugo" --minify
