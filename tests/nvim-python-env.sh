#!/usr/bin/env bash
set -euo pipefail

source_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
manifest_dir="$source_dir/dot_config/exact_nvim/data/virtualenvs/python"
python_version="$(cat "$manifest_dir/.python-version")"

test_dir="$(mktemp -d)"
trap 'rm -rf "$test_dir"' EXIT

# Catches the Nix-pinned uv (.nix/uv.nix) drifting behind this manifest's
# requires-python / uv_build floor, e.g. after an automerged Renovate bump.
UV_PROJECT_ENVIRONMENT="$test_dir/venv" uv sync \
    --project "$manifest_dir" \
    --python "$python_version" \
    --no-install-project

echo "Neovim Python env syncs cleanly on Python $python_version"
