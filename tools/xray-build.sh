#!/usr/bin/env bash
set -euo pipefail

goos="${1:-}"
goarch="${2:-}"
out="${3:-}"
goarm="${4:-}"
licensedir="${5:-}"

if [ -z "$goos" ] || [ -z "$goarch" ] || [ -z "$out" ]; then
    echo "usage: xray-build.sh <goos> <goarch> <outdir> [goarm] [licensedir]" >&2
    exit 2
fi

repo="https://github.com/patterniha/Xray-core.git"
tag="v26.12.15"

if ! command -v go >/dev/null 2>&1; then
    echo "xray-build: no go toolchain on PATH" >&2
    exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

src="$work/xray"
git init --quiet "$src"
git -C "$src" config core.longpaths true
if ! git -C "$src" fetch --quiet --depth 1 "$repo" "refs/tags/$tag"; then
    echo "xray-build: cannot fetch $tag from $repo" >&2
    exit 1
fi
git -C "$src" checkout --quiet FETCH_HEAD

ext=""
if [ "$goos" = "windows" ]; then
    ext=".exe"
fi

mkdir -p "$out"
version="${tag#v}"
stamp="-s -w -X github.com/xtls/xray-core/core.build=$version"

(
    cd "$src"
    if [ "$goos" = "android" ]; then
        if [ -z "${CC:-}" ]; then
            echo "xray-build: GOOS=android requires CC (Android NDK clang)" >&2
            exit 2
        fi
        export GOOS="$goos" GOARCH="$goarch" GOARM="$goarm" CGO_ENABLED=1
        go build -buildmode=pie -trimpath -ldflags "$stamp -checklinkname=0" \
            -o "$out/xray$ext" ./main
    else
        export GOOS="$goos" GOARCH="$goarch" GOARM="$goarm" CGO_ENABLED=0
        go build -trimpath -ldflags "$stamp" -o "$out/xray$ext" ./main
    fi
)

if [ -n "$licensedir" ]; then
    mkdir -p "$licensedir"
    copied=""
    for f in "$src"/LICENSE* "$src"/LICENCE* "$src"/COPYING* "$src"/NOTICE*; do
        [ -f "$f" ] || continue
        name="$(basename "$f")"
        case "$name" in
            *.*) ;;
            *) name="$name.txt" ;;
        esac
        cp "$f" "$licensedir/xray-$name"
        copied="$copied xray-$name"
    done
    if [ -z "$copied" ]; then
        echo "xray-build: xray-core source has no license file" >&2
        exit 1
    fi
    echo "xray-build: license files ->$copied"
fi

echo "xray-build: $goos/$goarch ->"
ls -l "$out/xray$ext"
