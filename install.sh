#!/bin/sh
# Installs Kurt on Linux and macOS:
#
#   curl -fsSL https://raw.githubusercontent.com/iyikurt/kurt/main/install.sh | sh
#
# It checks what building needs, installs iyi with iyi's own installer when it
# is missing, clones the latest release of Kurt into ~/.local/share/kurt,
# builds it and links `kurt` into ~/.local/bin.
#
#   KURT_VERSION  a tag to install, such as v0.5.0 (default: the latest)
#   KURT_DIR      where the checkout goes (default: ~/.local/share/kurt)
#   PREFIX        where `kurt` is linked, in PREFIX/bin (default: ~/.local)
#   KURT_REPO     where to clone from (default: github.com/iyikurt/kurt)
set -eu

REPO=${KURT_REPO:-https://github.com/iyikurt/kurt.git}
DIR=${KURT_DIR:-$HOME/.local/share/kurt}
PREFIX=${PREFIX:-$HOME/.local}

say() { printf '%s\n' "$*"; }
die() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "$1 is missing: $2"; }

case "$(uname -s)" in
  Darwin) tools="xcode-select --install" ;;
  Linux) tools="on Debian and Ubuntu: sudo apt install build-essential git libsqlite3-dev" ;;
  *) die "this installs on Linux and macOS; on Windows, see https://github.com/iyikurt/kurt#getting-started" ;;
esac

need git "$tools"
need make "$tools"
need cc "$tools"
printf '#include <sqlite3.h>\n' | cc -E -x c - >/dev/null 2>&1 ||
  die "SQLite's headers are missing: $tools"

# iyi builds Kurt, and Kurt's applications. Its own installer checks the
# release's checksums.
if ! command -v iyi >/dev/null 2>&1; then
  PATH="$HOME/.local/bin:$PATH"
fi
if ! command -v iyi >/dev/null 2>&1; then
  need curl "install it, then run this again"
  say "iyi is not installed; installing it with its own installer (https://iyi.dev/install/)"
  curl -fsSL https://raw.githubusercontent.com/iyilang/iyi/master/install.sh | sh
  command -v iyi >/dev/null 2>&1 || die "iyi was installed, but is not on your PATH: add $HOME/.local/bin to it and run this again"
fi

VERSION=${KURT_VERSION:-}
if [ -z "$VERSION" ]; then
  VERSION=$(git ls-remote --tags --refs "$REPO" 'v*' | sed 's|.*refs/tags/||' |
    sort -t. -k1.2,1n -k2,2n -k3,3n | tail -n 1)
  [ -n "$VERSION" ] || die "no release tag found in $REPO"
fi

if [ -d "$DIR/.git" ]; then
  git -C "$DIR" fetch -q --tags
else
  say "cloning $REPO into $DIR"
  git clone -q "$REPO" "$DIR"
fi
git -C "$DIR" checkout -q "$VERSION" || die "could not check out $VERSION in $DIR"

say "building Kurt $VERSION"
make -C "$DIR" install PREFIX="$PREFIX" >/dev/null

"$PREFIX/bin/kurt" version
case ":$PATH:" in
  *":$PREFIX/bin:"*) ;;
  *) say "add $PREFIX/bin to your PATH:  export PATH=\"$PREFIX/bin:\$PATH\"" ;;
esac
