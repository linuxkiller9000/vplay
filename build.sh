#!/usr/bin/env bash
# vplay build/install helper for Arch Linux.
#   ./build.sh                 build the vplay-bin package and install it (pacman, asks for sudo)
#   ./build.sh --bundle FILE   same, but use a vplay-linux-x86_64.tar.gz you already downloaded
#   ./build.sh --no-install    only build the package, leave the .pkg.tar.zst in the current dir
#   ./build.sh --run [args]    run straight from source (no install, no root)
#   ./build.sh --uninstall     remove the installed package
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/linuxkiller9000/vplay/main"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

die()  { echo "build.sh: error: $*" >&2; exit 1; }
info() { echo "==> $*"; }
need() { command -v "$1" >/dev/null 2>&1 || die "'$1' not found. $2"; }

usage() { sed -n '2,7p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

as_root() { if [ "$(id -u)" -eq 0 ]; then "$@"; else need sudo "Install sudo or run as root."; sudo "$@"; fi; }

bundle=""; install=1; mode="package"
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --bundle) [ $# -ge 2 ] || die "--bundle needs a file path"; bundle="$2"; shift 2 ;;
    --no-install) install=0; shift ;;
    --run) mode="run"; shift; break ;;
    --uninstall) mode="uninstall"; shift ;;
    *) die "unknown option '$1' (see --help)" ;;
  esac
done

case "$mode" in
uninstall)
  need pacman "This script is for Arch Linux."
  found=0
  for p in vplay-bin vplay-git; do
    if pacman -Q "$p" >/dev/null 2>&1; then found=1; info "removing $p"; as_root pacman -Rns --noconfirm "$p"; fi
  done
  [ "$found" -eq 1 ] || info "vplay is not installed as a package, nothing to remove"
  ;;

run)
  [ -f "$HERE/vplay/__main__.py" ] || die "--run needs a source checkout (vplay/ folder next to build.sh). Clone with: git clone --depth 1 https://github.com/linuxkiller9000/vplay"
  need python "Install it: sudo pacman -S python"
  need ffmpeg "Install it: sudo pacman -S ffmpeg"
  python -c 'import PySide6.QtQuick, PySide6.QtMultimedia' 2>/dev/null || die "PySide6 or Qt Multimedia is missing. Install: sudo pacman -S pyside6 qt6-multimedia (optional engine: sudo pacman -S vlc python-vlc)"
  cd "$HERE"
  exec python -m vplay "$@"
  ;;

package)
  [ "$(id -u)" -ne 0 ] || die "do not run as root, makepkg refuses to. Run as your normal user, sudo is used only for the install step."
  need makepkg "This script is for Arch Linux (needs base-devel)."
  need curl "Install it: sudo pacman -S curl"
  work="$(mktemp -d "${TMPDIR:-/tmp}/vplay-build.XXXXXX")"
  trap 'rm -rf "$work"' EXIT

  if [ -f "$HERE/packaging/PKGBUILD" ]; then
    cp "$HERE/packaging/PKGBUILD" "$work/PKGBUILD"
  else
    info "fetching PKGBUILD"
    curl -fsSL "$REPO_RAW/packaging/PKGBUILD" -o "$work/PKGBUILD" || die "could not download PKGBUILD (no network?)"
  fi
  ver="$(sed -n 's/^pkgver=//p' "$work/PKGBUILD" | head -1)"
  [ -n "$ver" ] || die "could not read pkgver from PKGBUILD"
  tarname="vplay-$ver-linux-x86_64.tar.gz"

  # Reuse an already downloaded bundle so nothing is downloaded twice.
  if [ -z "$bundle" ]; then
    for c in "$PWD/vplay-linux-x86_64.tar.gz" "$HERE/vplay-linux-x86_64.tar.gz" \
             "$HOME/Downloads/vplay-linux-x86_64.tar.gz" "$PWD/$tarname"; do
      [ -f "$c" ] && { bundle="$c"; break; }
    done
  fi
  if [ -n "$bundle" ]; then
    [ -f "$bundle" ] || die "bundle not found: $bundle"
    info "using local bundle: $bundle"
    cp "$bundle" "$work/$tarname"
  else
    info "no local bundle found, makepkg will download it (about 237 MB, use wifi)"
  fi

  out="$PWD"
  cd "$work"
  if [ "$install" -eq 1 ]; then
    need sudo "Install sudo, or use --no-install and then: sudo pacman -U vplay-bin-*.pkg.tar.zst"
    makepkg -si --noconfirm || die "makepkg failed. A wrong --bundle file fails the checksum: it must be the v$ver release tarball."
  else
    makepkg -f || die "makepkg failed. A wrong --bundle file fails the checksum: it must be the v$ver release tarball."
    cp -f ./*.pkg.tar.zst "$out/"
    info "package written to $out"
  fi
  [ "$install" -eq 1 ] && info "done. Run: vplay"
  ;;
esac
