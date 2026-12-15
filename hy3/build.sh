#!/usr/bin/env bash
set -euo pipefail

here=$(dirname "$(readlink -f "$0")")
patch="$here/hy3-stacked.patch"
src="${HY3_SRC:-$here/src}"
plugins="${HY3_PLUGINS:-$HOME/.config/hypr/plugins}"
upstream="https://github.com/outfoxxed/hy3"
stamp="$src/.git/hy3-patch-sha"
force=0
if [ "${1:-}" = "--force" ]; then force=1; fi

die() { echo "$*" >&2; exit 1; }
sha() { sha256sum | cut -d' ' -f1; }
tree_diff() { git -C "$src" diff --no-ext-diff --full-index; }

apply_patch() {
    git -C "$src" checkout -q --detach "$pin"
    rm -rf "$src/build"
    sha <"$patch" >"$stamp"
    if ! git -C "$src" apply "$patch" 2>/dev/null; then
        git -C "$src" apply --3way "$patch" \
            || die "$patch does not apply cleanly to hy3 $pin: resolve the conflicts in $src, then run this script again"
        git -C "$src" reset -q
    fi
}

export_patch() {
    local tmp extra
    tmp=$(mktemp)
    tree_diff >"$tmp"
    if ! cmp -s "$tmp" "$patch"; then
        cp "$tmp" "$patch"
        echo "updated $patch from $src"
    fi
    rm -f "$tmp"
    sha <"$patch" >"$stamp"
    extra=$(git -C "$src" ls-files --others --exclude-standard)
    [ -z "$extra" ] || echo "warning: new files in $src are not in the patch:" $extra
}

command -v Hyprland >/dev/null || die "Hyprland is not installed"
info=$(Hyprland --version)
info=${info%%$'\n'*}
version=$(sed -n 's/^Hyprland \([0-9.]*\) .*/\1/p' <<<"$info")
commit=$(sed -n 's/.* at commit \([0-9a-f]*\) .*/\1/p' <<<"$info")
[ -n "$version" ] && [ -n "$commit" ] || die "could not read the Hyprland version from: $info"

fresh=0
if [ ! -d "$src/.git" ]; then
    git clone -q "$upstream" "$src"
    fresh=1
else
    git -C "$src" fetch -q origin || echo "could not reach the hy3 repository, using the local copy"
fi

pin=$(git -C "$src" show origin/master:hyprpm.toml | sed -n "s/.*\"$commit\", *\"\([0-9a-f]*\)\".*/\1/p" | tail -n1)
[ -n "$pin" ] || die "hy3 has no release for Hyprland $version yet"

if [ "$fresh" = 1 ]; then
    apply_patch
else
    unmerged=$(git -C "$src" diff --name-only --diff-filter=U)
    if [ -n "$unmerged" ]; then
        if (cd "$src" && grep -lE '^(<<<<<<<|>>>>>>>) ' $unmerged) >/dev/null 2>&1; then
            die "unresolved conflicts in $src:" $unmerged
        fi
        git -C "$src" reset -q
    fi
    patch_sha=$(sha <"$patch")
    tree_sha=$(tree_diff | sha)
    if [ "$tree_sha" != "$patch_sha" ]; then
        last=$(cat "$stamp" 2>/dev/null || true)
        if [ "$last" = "$tree_sha" ]; then
            echo "$patch is newer than $src: applying it (the old tree goes to git stash)"
            git -C "$src" stash -q
            apply_patch
        elif [ "$last" != "$patch_sha" ]; then
            die "both $patch and $src changed since the last build: keep one (git -C $src stash, or restore the patch file), then run this script again"
        fi
    fi
    if [ "$(git -C "$src" rev-parse HEAD)" != "$pin" ]; then
        changed=0
        git -C "$src" diff --quiet || changed=1
        [ "$changed" = 0 ] || git -C "$src" stash -q
        git -C "$src" checkout -q --detach "$pin"
        rm -rf "$src/build"
        if [ "$changed" = 1 ] && ! git -C "$src" stash pop -q; then
            die "the patch does not apply cleanly to hy3 $pin: resolve the conflicts in $src, then run this script again"
        fi
    fi
fi

key="$commit $pin $(tree_diff | sha)"
keyfile="$plugins/hy3-$version.key"
latest=""
for f in "$plugins"/hy3-"$version"-*.so; do
    if [ -e "$f" ]; then latest=$f; fi
done
if [ "$force" = 0 ] && [ -n "$latest" ] && [ "$(cat "$keyfile" 2>/dev/null || true)" = "$key" ]; then
    export_patch
    echo "hy3 for Hyprland $version is up to date: $latest"
    exit 0
fi

cache="$src/build/CMakeCache.txt"
if [ -f "$cache" ] && ! grep -qxF "CMAKE_HOME_DIRECTORY:INTERNAL=$src" "$cache"; then
    rm -rf "$src/build"
fi
cmake -S "$src" -B "$src/build" -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build "$src/build"

mkdir -p "$plugins"
new="$plugins/hy3-$version-$(date +%Y%m%d-%H%M%S).so"
cp "$src/build/libhy3.so" "$new"
echo "$key" >"$keyfile"

running=$(hyprctl version 2>/dev/null || hyprctl -i 0 version 2>/dev/null || true)
running=$(sed -n '1s/^Hyprland \([0-9.]*\) .*/\1/p' <<<"$running")
for old in "$plugins"/hy3-*.so; do
    case "$old" in
        "$new") ;;
        "$plugins/hy3-$running-"*) [ "$running" != "$version" ] || rm -f "$old" ;;
        *) rm -f "$old" ;;
    esac
done
for k in "$plugins"/hy3-*.key; do
    [ -e "$k" ] || continue
    v=${k##*/hy3-}
    v=${v%.key}
    compgen -G "$plugins/hy3-$v-*.so" >/dev/null || rm -f "$k"
done

export_patch
echo "installed $new"
echo "it loads at the next login into Hyprland $version; a running session of that version takes it with: hyprctl reload (tab and stack groups are then flattened)"
