#!/bin/bash
# Packs TopIsland.app (with its Live Activity extension) into an unsigned IPA.
# Usage: scripts/package_ipa.sh <TopIsland.app> <output.ipa>
set -euo pipefail
APP="$1"
OUT="$2"
WORK="$(mktemp -d)"
mkdir -p "$WORK/Payload"
cp -a "$APP" "$WORK/Payload/"
echo "Contents:"
ls "$WORK/Payload/$(basename "$APP")"
ls "$WORK/Payload/$(basename "$APP")/PlugIns" || echo "No PlugIns folder"
(cd "$WORK" && zip -qry "$OLDPWD/$OUT" Payload)
ls -la "$OUT"
