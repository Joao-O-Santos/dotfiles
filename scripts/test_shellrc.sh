#!/usr/bin/env bash
# Regression checks for the shellrc command surface and script-backed tools.
set -euo pipefail

scripts_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config_dir="$(cd -- "$scripts_dir/.." && pwd)"
tmp_home="$(mktemp -d)"
trap 'rm -rf "$tmp_home"' EXIT
mkdir -p "$tmp_home/.config/pi"
ln -s "$scripts_dir" "$tmp_home/.config/scripts"
ln -s "$config_dir/pandoc" "$tmp_home/.config/pandoc"
: > "$tmp_home/.config/pi/secrets.env"
printf '# Example\n\nSome text.\n' > "$tmp_home/draft with spaces.md"

HOME="$tmp_home" bash --noprofile --norc -e -c '
    source "$1"

    # Standalone scripts are available by their filenames through PATH.
    for name in f.sh o.sh pull_all.sh toc.sh tso.sh chkdrft.sh; do
        command -v "$name" >/dev/null || { echo "Missing script in PATH: $name" >&2; exit 1; }
    done
    if alias record >/dev/null 2>&1 || alias record_no_audio >/dev/null 2>&1; then
        echo "Recording scripts should be called directly, without aliases" >&2
        exit 1
    fi
    alias tdf | grep -q "tdf --fullscreen" || { echo "Wrong tdf alias" >&2; exit 1; }
    # Keep only the conversion shorthands as shell functions.
    for name in tmd tpres tdx; do
        declare -F "$name" >/dev/null || { echo "Missing shortcut: $name" >&2; exit 1; }
    done
    for name in f o pull_all toc tso chkdrft; do
        if declare -F "$name" >/dev/null; then
            echo "Unnecessary wrapper function remains: $name" >&2
            exit 1
        fi
    done
    if command -v twrd >/dev/null; then
        echo "Retired command twrd is still available" >&2
        exit 1
    fi

    chkdrft.sh "$2" >/dev/null
    toc.sh "$2" >/dev/null
    if toc.sh "$2.missing" >/dev/null 2>&1; then
        echo "toc.sh accepted a missing file" >&2
        exit 1
    fi
    if command -v pandoc >/dev/null; then
        tdx "$2" >/dev/null
        [[ -s "${2%.md}.docx" ]] || { echo "DOCX conversion failed" >&2; exit 1; }
        if tdx "$2" >/dev/null 2>&1; then
            echo "DOCX conversion overwrote an existing file" >&2
            exit 1
        fi
    else
        echo "Skipping DOCX conversion check: pandoc not installed"
    fi
' _ "$config_dir/shellrc" "$tmp_home/draft with spaces.md"

echo "shellrc regression checks passed"
