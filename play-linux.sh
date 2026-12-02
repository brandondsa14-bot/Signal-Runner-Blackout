#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"
exec ./playable/linux-x86_64/Signal-Runner-Blackout
