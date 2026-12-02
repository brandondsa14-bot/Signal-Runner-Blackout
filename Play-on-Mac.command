#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"
if ! command -v odin >/dev/null 2>&1; then
    echo 'Open this game folder in the VS Code terminal where odin runs, then type: odin run src'
    exit 1
fi
exec odin run src
