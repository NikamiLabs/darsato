#!/usr/bin/env bash
set -euo pipefail

version="${1:?Pass the semantic release version}"
build_number="${GITHUB_RUN_NUMBER:-1}"
repository="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}"
: "${VERCEL_TOKEN:?Set the VERCEL_TOKEN repository secret}"
: "${VERCEL_ORG_ID:?Set the VERCEL_ORG_ID repository secret}"
: "${VERCEL_PROJECT_ID:?Set the VERCEL_PROJECT_ID repository secret}"

flutter pub get
flutter build web --release --no-web-resources-cdn --base-href /app/ \
  --build-name "$version" --build-number "$build_number"
flutter build apk --release \
  --build-name "$version" --build-number "$build_number"

rm -rf dist
mkdir -p dist/site/app
cp -R landing/. dist/site/
cp -R build/web/. dist/site/app/
cp build/app/outputs/flutter-apk/app-release.apk dist/darsato.apk
(cd dist/site && zip -qr ../darsato-web.zip app)
apk_bytes="$(python3 -c 'from pathlib import Path; print(Path("dist/darsato.apk").stat().st_size)')"
python3 scripts/write-release-metadata.py "$version" "$repository" dist/site "$apk_bytes"
