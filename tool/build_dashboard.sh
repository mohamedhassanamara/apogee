#!/bin/bash
# Builds the dashboard into assets/dashboard, which is committed and shipped inside the app.
cd "$(dirname "$0")/../web_dashboard" || exit 1
[ -d node_modules ] || npm ci || exit 1
npm run -s typecheck && npx vite build --logLevel warn || exit 1
cd ..
# Flutter does not include sub-folders by itself, so every folder must be listed.
for d in $(find assets/dashboard -type d); do
  grep -q "^    - $d/$" pubspec.yaml || { echo "pubspec.yaml does not list $d/"; exit 1; }
done
# Nothing may be loaded from the internet.
if grep -rhoE "(src|href)=\"https?://[^\"]+|url\(https?://[^)]+|import\(\"https?://[^\"]+" assets/dashboard; then echo "external address in the build"; exit 1; fi
du -sh assets/dashboard | cut -f1
