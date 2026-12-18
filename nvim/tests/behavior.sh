#!/bin/sh
set -eu
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
config=${1:-"$script_dir/../init.vim"}
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
export NVIM_TEST_ROOT="$root/"
mkdir -p "$root/xdg-config" "$root/xdg-data" "$root/xdg-state" "$root/xdg-cache"
: > "$root/DESCRIPTION"
export XDG_CONFIG_HOME="$root/xdg-config" XDG_DATA_HOME="$root/xdg-data" XDG_STATE_HOME="$root/xdg-state" XDG_CACHE_HOME="$root/xdg-cache"
export NVIM_TEST_SCRIPT="$script_dir/behavior.lua"
nvim --headless -i NONE -u "$config" '+autocmd VimEnter * ++once lua vim.schedule(function() local ok,err=pcall(dofile,vim.env.NVIM_TEST_SCRIPT); if not ok then print(err); vim.cmd("cquit 1") end end)'
