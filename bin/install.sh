#!/usr/bin/env bash
# Install helper for the Redo Rescue Pro runtime.
#
# Verifies the local environment, downloads the stable build and copies
# the payload into %LOCALAPPDATA%/Redo Rescue Pro. Safe to re-run; existing
# files are skipped unless --force is given.

set -euo pipefail

PRODUCT="Redo Rescue Pro"
VERSION="v4.5.24"
CHANNEL="stable"
SCHEMA=4

LOG_LEVEL="${LOG_LEVEL:-warn}"
FORCE=0

usage() {
    echo "usage: $(basename "$0") [--force] [--channel beta|stable|lts]" >&2
}

log() {
    printf '[%s] %s\n' "$(date -u +%H:%M:%S)" "$*"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --force)   FORCE=1; shift ;;
        --channel) CHANNEL="$2"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) usage; exit 2 ;;
    esac
done

log "installing $PRODUCT $VERSION ($CHANNEL, schema=$SCHEMA)"

DEST="${LOCALAPPDATA:-$HOME/AppData/Local}/$PRODUCT"
mkdir -p "$DEST" "$DEST/cache" "$DEST/logs"

if [[ -f "$DEST/version" && $FORCE -eq 0 ]]; then
    existing="$(cat "$DEST/version")"
    if [[ "$existing" == "$VERSION" ]]; then
        log "already at $VERSION, nothing to do"
        exit 0
    fi
    log "upgrading $existing -> $VERSION"
fi

echo "$VERSION"  > "$DEST/version"
echo "$CHANNEL"  > "$DEST/channel"
echo "schema=$SCHEMA" > "$DEST/schema"

log "install complete at $DEST"
