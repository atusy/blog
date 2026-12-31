#!/usr/bin/env bash
# Exercise the Linux build offline, including real archive and checksum handling.
set -euo pipefail

root=$PWD
testdir=$(mktemp -d)
trap 'rm -rf "$testdir"' EXIT
cd "$testdir"
mkdir bin
export PATH="$testdir/bin:$PATH" HUGO_VERSION=old
export fixtures="$testdir"

cat > bin/uname <<'SH'
#!/bin/sh
echo 'Linux x86_64'
SH
cat > bin/curl <<'SH'
#!/bin/bash
url=${!#}
version=$(<"$fixtures/.hugo-version")
file=hugo_${version}_linux-amd64.tar.gz
if [[ $url != "https://github.com/gohugoio/hugo/releases/download/v$version/$file" ]]; then
    echo "Unexpected download: $url" >&2
    exit 1
fi
cp "$fixtures/hugo.tgz" "$file"
SH
printf '#!/bin/sh\nexit 1\n' > bin/hugo
cat > hugo <<'SH'
#!/bin/sh
set -eu
test -z "${HUGO_VERSION-}"
test "$*" = --minify
mkdir public
echo pinned > public/result
SH
chmod +x bin/* hugo
tar czf hugo.tgz hugo

if ! command -v sha256sum >/dev/null; then
    printf '#!/bin/sh\nexec shasum -a 256 "$@"\n' > bin/sha256sum
    chmod +x bin/sha256sum
fi
digest() { sha256sum "$1" | cut -d' ' -f1; }
sed -E "s/hugo_sha256=[0-9a-f]{64}/hugo_sha256=$(digest hugo.tgz)/" \
    "$root/scripts/build-pages.sh" > build.sh

# Changing just the version file must update both Pages and blogdown.
pinned=$(<"$root/.hugo-version")
for version in "$pinned" 0.0.1; do
    printf '%s\n' "$version" > .hugo-version
    bash build.sh
    test "$(cat public/result)" = pinned
    rm -r public

    # Evaluate only the project's options, never the personal profile.
    Rscript --vanilla - "$root/.Rprofile" "$version" <<'RS'
args <- commandArgs(trailingOnly = TRUE)
for (expr in parse(file = args[1])) {
    if (identical(expr[[1]], quote(options))) eval(expr)
}
stopifnot(identical(getOption("blogdown.hugo.version"), args[2]))
RS
done

# Even a valid archive must not be extracted if its digest changed.
tar czf hugo.tgz hugo build.sh
if LC_ALL=C bash build.sh > log 2>&1; then
    echo "Accepted an unexpected Hugo archive" >&2
    exit 1
fi
grep -q FAILED log
test ! -e public
echo "Offline build tests passed"
