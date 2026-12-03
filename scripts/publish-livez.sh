#!/bin/bash
# Publish the page at livez.art/eventos: copy index.html into the Livez repo (ruicarest/cartaz, served by
# GitHub Pages on livez.art) as eventos/index.html, then commit and push only that file.
# The events themselves come from Supabase at view time, so this is only needed when index.html changes.
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
LIVEZ="${LIVEZ_REPO:-$HOME/Projects/cartaz}"
FALLBACK="https://ruicarest.github.io/agenda-porto/data/events.json"

git -C "$LIVEZ" diff --quiet && git -C "$LIVEZ" diff --cached --quiet || { echo "Livez repo has uncommitted changes; aborting" >&2; exit 1; }
git -C "$LIVEZ" pull -q --ff-only
mkdir -p "$LIVEZ/eventos"
# the local fallback file doesn't exist under livez.art: point it at this repo's GitHub Pages copy
sed "s#fetch(\"data/events.json\"#fetch(\"$FALLBACK\"#" "$HERE/index.html" > "$LIVEZ/eventos/index.html"
grep -q "$FALLBACK" "$LIVEZ/eventos/index.html" || { echo "fallback rewrite failed" >&2; exit 1; }
cd "$LIVEZ"
git add eventos/index.html
if git diff --cached --quiet; then echo "livez.art/eventos already up to date"; exit 0; fi
git commit -q -m "Update the events agenda page (livez.art/eventos) from agenda-porto $(git -C "$HERE" rev-parse --short HEAD)"
git push -q
echo "pushed: https://livez.art/eventos/"
