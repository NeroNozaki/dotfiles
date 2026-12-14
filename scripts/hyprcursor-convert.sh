#!/usr/bin/env bash
# Convert an XCursor theme (the classic ~/.icons/<name>/cursors layout) into a
# hyprcursor theme and install it, so Hyprland can use it server-side and
# `hyprctl setcursor` works.
#
# Usage:
#   hyprcursor-convert.sh <xcursor-theme-dir> [theme-name] [dest-dir]
#
# Defaults:
#   theme-name = basename of the dir
#   dest-dir   = ~/.local/share/icons
#
# Result:
#   <dest-dir>/theme_<theme-name>/   (compiled hyprcursor theme)
#   HYPRCURSOR_THEME=<theme-name>    (manifest name) or theme_<theme-name> (dir name)
#
# Needs nothing installed system-wide: hyprcursor-util (and its runtime dep
# xcur2png) are pulled in via `nix shell`.

set -euo pipefail

SRC="${1:?usage: $0 <xcursor-theme-dir> [theme-name] [dest-dir]}"
NAME="${2:-$(basename "$SRC")}"
DEST="${3:-$HOME/.local/share/icons}"

SRC="${SRC%/}"

[[ -d "$SRC/cursors" ]] || {
    echo "error: $SRC does not look like an XCursor theme (no cursors/ subdir)" >&2
    exit 1
}

WORK="$(mktemp -d "${TMPDIR:-/tmp}/hyprcursor-convert.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

NIX=(nix shell --offline nixpkgs#hyprcursor nixpkgs#xcur2png -c)
# --offline keeps the noise down when the tools are already in the store;
# fall back to a normal (possibly downloading) shell if they aren't.
"${NIX[@]}" true >/dev/null 2>&1 || NIX=(nix shell nixpkgs#hyprcursor nixpkgs#xcur2png -c)

echo "==> Sanitizing copy of $SRC"
cp -a "$SRC" "$WORK/xcursor"

# A valid XCursor file starts with the magic "Xcur". Theme packs regularly
# contain junk files (e.g. a stray 1-byte "e"), and xcur2png produces an empty
# .conf for those, which leaves a shape dir with no meta.hl and makes
# `hyprcursor-util -c` fail with "Invalid meta (missing?)".
for f in "$WORK"/xcursor/cursors/*; do
    if [[ "$(head -c4 "$f")" != "Xcur" ]]; then
        echo "    skipping invalid cursor file: $(basename "$f")"
        rm -f "$f"
    fi
done

echo "==> Extracting to working state"
"${NIX[@]}" hyprcursor-util -x "$WORK/xcursor" -o "$WORK" --resize bilinear >/dev/null

STATE="$WORK/extracted_xcursor"

echo "==> Dropping unusable shapes"
for d in "$STATE"/hyprcursors/*/; do
    if [[ ! -s "$d/meta.hl" ]] || ! grep -q 'define_size' "$d/meta.hl"; then
        echo "    dropping: $(basename "$d")"
        rm -rf "$d"
    fi
done

echo "==> Naming theme '$NAME'"
sed -i "s/^name = .*/name = $NAME/" "$STATE/manifest.hl"

echo "==> Compiling"
mkdir -p "$WORK/out"
"${NIX[@]}" hyprcursor-util -c "$STATE" -o "$WORK/out" >/dev/null

echo "==> Installing to $DEST/theme_$NAME"
mkdir -p "$DEST"
rm -rf "$DEST/theme_$NAME"
cp -a "$WORK/out/theme_$NAME" "$DEST/"

echo
echo "Done. $(ls "$DEST/theme_$NAME/hyprcursors"/*.hlc | wc -l) shapes installed."
echo "Preview live:  hyprctl setcursor '$NAME' 24"
echo "Persist:       hl.env(\"HYPRCURSOR_THEME\", \"$NAME\")"
echo "GTK apps still need the XCursor theme via XCURSOR_THEME."
