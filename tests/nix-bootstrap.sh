#!/usr/bin/env bash
set -euo pipefail

source_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d)"
trap 'rm -rf "$test_dir"' EXIT

# A saved script PATH may omit Nix despite inheriting its shell-init flag.
mkdir -p "$test_dir/home/.nix-profile/bin"
printf '#!/bin/sh\nexit 0\n' >"$test_dir/home/.nix-profile/bin/nix"
chmod +x "$test_dir/home/.nix-profile/bin/nix"
# shellcheck disable=SC2016
env HOME="$test_dir/home" XDG_STATE_HOME="$test_dir/home/.local/state" PATH=/usr/bin:/bin __ETC_PROFILE_NIX_SOURCED=1 \
    /bin/sh -eu -c '. "$1"; command -v nix >/dev/null; nix --version' sh "$source_dir/dot_config/shell/nix.sh"

# Use functions so a system Nix profile cannot override these test doubles.
nix() {
    printf '%s\n' "$*" >>"$TEST_NIX_LOG"
    [[ "${TEST_BUILD_FAIL:-0}" == 0 ]] || return 1
    printf '%s\n' "${TEST_STORE_PATH:-/nix/store/test-dotfiles-tools}"
}
nix-env() {
    printf '%s\n' "$*" >>"$TEST_PROFILE_LOG"
}
export -f nix nix-env
export TEST_NIX_LOG="$test_dir/nix.log"
export TEST_PROFILE_LOG="$test_dir/profile.log"

# Give child processes a disposable home without changing this shell's HOME.
env HOME="$test_dir/home" bash "$source_dir/.install-password-manager.sh"
grep -q '#onepassword' "$TEST_NIX_LOG"
grep -q -- "--profile $test_dir/home/.local/state/nix/profiles/dotfiles --set /nix/store/test-dotfiles-tools" "$TEST_PROFILE_LOG"

# A working managed CLI avoids both network/evaluation and profile mutations.
mkdir -p "$test_dir/home/.local/state/nix/profiles/dotfiles/bin"
printf '#!/bin/sh\nexit 0\n' >"$test_dir/home/.local/state/nix/profiles/dotfiles/bin/op"
chmod +x "$test_dir/home/.local/state/nix/profiles/dotfiles/bin/op"
: >"$TEST_NIX_LOG"
: >"$TEST_PROFILE_LOG"
env HOME="$test_dir/home" bash "$source_dir/.install-password-manager.sh"
[[ ! -s "$TEST_NIX_LOG" && ! -s "$TEST_PROFILE_LOG" ]]

# A failed full build must not replace the working profile.
if env HOME="$test_dir/home" TEST_BUILD_FAIL=1 bash "$source_dir/.install-nix-packages.sh"; then
    echo "Expected the failed build to stop installation" >&2
    exit 1
fi
[[ ! -s "$TEST_PROFILE_LOG" ]]

env HOME="$test_dir/home" bash "$source_dir/.install-nix-packages.sh"
grep -q '#default' "$TEST_NIX_LOG"
grep -q -- '--set /nix/store/test-dotfiles-tools' "$TEST_PROFILE_LOG"

# A Nix profile links to app bundles in the store. Spotlight needs real files.
export TEST_STORE_PATH="$test_dir/profile"
apps="$test_dir/home/Applications/Nix Apps"
mkdir -p "$TEST_STORE_PATH"/{Applications,bin} "$test_dir/Firefox.app" "$apps/Old.app"
ln -s "$(command -v rsync)" "$TEST_STORE_PATH/bin/rsync"
ln -s "$test_dir/Firefox.app" "$TEST_STORE_PATH/Applications/Firefox.app"
touch "$apps/notes.txt" "$test_dir/Firefox.app/firefox"
mdimport() { :; }
export -f mdimport
env HOME="$test_dir/home" bash "$source_dir/.install-nix-packages.sh"
[[ -f "$apps/Firefox.app/firefox" && ! -L "$apps/Firefox.app" ]]
[[ -f "$apps/notes.txt" && ! -e "$apps/Old.app" ]]

mv "$apps" "$test_dir/elsewhere"
ln -s "$test_dir/elsewhere" "$apps"
: >"$TEST_PROFILE_LOG"
if env HOME="$test_dir/home" bash "$source_dir/.install-nix-packages.sh" 2>"$test_dir/error"; then
    echo "Expected a symlinked app directory to stop installation" >&2
    exit 1
fi
grep -q 'symlink' "$test_dir/error"
[[ ! -s "$TEST_PROFILE_LOG" ]]
echo "Nix bootstrap tests passed"
