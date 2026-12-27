#!/bin/sh
# Webversion nach docs/ bauen. Danach committen und nach main pushen, GitHub Pages veröffentlicht docs/
cd "$(dirname "$0")/.." && godot --headless --import . >/dev/null 2>&1
godot --headless --path . --export-release Web docs/index.html && cp web/fest/* docs/
