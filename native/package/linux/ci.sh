#!/bin/bash
# Builds one Linux AppImage on a native Linux host (the GitHub Actions runner), with the same pinned downloads and the same
# package/linux/build.sh as native/package-linux.sh, which does it in Apple's `container` tool on a Mac. Needs docker, curl, sha256sum
# and ImageMagick. No game data is needed or read: there is no smoke run here (that needs your game); the checks below stand in.
#   native/package/linux/ci.sh <x86_64|aarch64>
# Output: native/dist/BioForge-<commit>-<arch>.AppImage. The pins below are the ones in package-linux.sh: change both together.
set -euo pipefail

SDL_VERSION=3.4.20
SDL_SHA256=f3bb06f55bed9557227a700af2ea62e49497ebdf58037732a731a5fb3ef8581f
RUNTIME_TAG=20251108
RUNTIME_SHA256_x86_64=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d
RUNTIME_SHA256_aarch64=00cbdfcf917cc6c0ff6d3347d59e0ca1f7f45a6df1a428a0d6d8a78664d87444
BUILD_IMAGE=docker.io/library/swift:6.4-jammy

machine=${1:-}
case $machine in x86_64|aarch64) ;; *) echo "usage: $0 <x86_64|aarch64>" >&2; exit 2 ;; esac
[ "$(uname -m)" = "$machine" ] || { echo "this host is $(uname -m): build $machine on a $machine host" >&2; exit 2; }

cd "$(dirname "$0")/../.."
native=$PWD
dist=$native/dist; cache=$dist/cache
mkdir -p "$cache"

fetch() {   # url sha256 file
    local url=$1 sum=$2 file=$cache/$3
    if [ ! -f "$file" ] || [ "$(sha256sum "$file" | cut -d' ' -f1)" != "$sum" ]; then
        curl -fsSL --retry 3 -o "$file.part" "$url"
        mv "$file.part" "$file"
    fi
    if [ "$(sha256sum "$file" | cut -d' ' -f1)" != "$sum" ]; then echo "checksum mismatch: $file" >&2; rm -f "$file"; exit 1; fi
}
fetch "https://github.com/libsdl-org/SDL/releases/download/release-$SDL_VERSION/SDL3-$SDL_VERSION.tar.gz" $SDL_SHA256 "SDL3-$SDL_VERSION.tar.gz"
sum_var=RUNTIME_SHA256_$machine
fetch "https://github.com/AppImage/type2-runtime/releases/download/$RUNTIME_TAG/runtime-$machine" "${!sum_var}" "runtime-$machine"
convert "$native/Resources/AppIcon.png" -resize 256x256 "$cache/bioforge-256.png"     # the original-artwork icon, never GOG's

commit=$(git rev-parse --short HEAD)
out="BioForge-$commit-$machine.AppImage"

echo "=== build $out"
docker run --rm -v "$native:/src:ro" -v "$dist:/dist" \
    -e SDL_VERSION=$SDL_VERSION -e RUNTIME="runtime-$machine" -e OUT="$out" -e COMMIT="$commit" \
    $BUILD_IMAGE bash /src/package/linux/build.sh
sudo chown -R "$(id -u):$(id -g)" "$dist"

echo "=== checks"
check=$(mktemp -d)
(cd "$check" && "$dist/$out" --appimage-extract >/dev/null)
# The package holds the program, SDL and the notices, never game data.
bad=$(cd "$check/squashfs-root" && find . -type f \( -iname '*.exe' -o -iname '*.iff' -o -iname '*.cam' -o -iname '*.smk' -o -iname '*.flc' -o -iname '*.wav' -o -iname '*.im1' -o -iname '*.opt' -o -iname '*.sf2' \) -print
    find . -type d \( -name ROOMS -o -name BODY -o -name ITEMS -o -name SCRIPT -o -name MONITORS -o -name INITGAME -o -name GAMEDAT \) -print)
if [ -n "$bad" ]; then echo "game data in the AppImage:" >&2; echo "$bad" >&2; exit 1; fi
ldd "$check/squashfs-root/usr/bin/BioForgeSDL" | grep -q 'not found' && { echo "missing libraries" >&2; exit 1; }
file "$dist/$out" | grep -qi "$( [ $machine = x86_64 ] && echo 'x86-64' || echo 'aarch64' )" || { echo "wrong architecture" >&2; exit 1; }
rm -rf "$check"
ls -l "$dist/$out"
echo "path=$dist/$out" >> "${GITHUB_OUTPUT:-/dev/null}"
