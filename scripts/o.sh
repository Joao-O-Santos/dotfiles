#!/bin/sh
# Open terminal-friendly files in the current terminal; delegate other files to xdg-open.
# Usage: o <file1> [file2] ...

if [ "$#" -eq 0 ]; then
    echo "Usage: o <file1> [file2] ..." >&2
    exit 1
fi

status=0
for file do
    if [ ! -e "$file" ]; then
        echo "Warning: $file does not exist" >&2
        status=1
        continue
    fi
    case $file in -*) file=./$file ;; esac
    mime_type=$(file --brief --mime-type -- "$file" 2>/dev/null || true)
    case $mime_type in
        application/pdf)
            if command -v tdf >/dev/null 2>&1; then
                tdf --fullscreen "$file" || status=1
            else
                (setsid xdg-open "$file" >/dev/null 2>&1 &)
            fi
            ;;
        image/jpeg|image/png|image/gif|image/webp|image/tiff|image/bmp|image/x-icon|image/vnd.microsoft.icon)
            if command -v viu >/dev/null 2>&1; then
                viu --name "$file" || status=1
            else
                (setsid xdg-open "$file" >/dev/null 2>&1 &)
            fi
            ;;
        text/html|application/xhtml+xml)
            (setsid xdg-open "$file" >/dev/null 2>&1 &)
            ;;
        text/*|image/svg+xml|application/json|application/xml|application/javascript|application/x-shellscript|application/x-sh)
            if command -v nvim >/dev/null 2>&1; then
                nvim -- "$file" || status=1
            else
                (setsid xdg-open "$file" >/dev/null 2>&1 &)
            fi
            ;;
        *) (setsid xdg-open "$file" >/dev/null 2>&1 &) ;;
    esac
done
exit "$status"
