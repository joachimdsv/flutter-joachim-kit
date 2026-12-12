#!/usr/bin/env bash
# Prepare a release of joachim_ui: bump the version, date the CHANGELOG,
# regenerate, commit and tag. Does not push.
#   tool/release.sh 0.2.0
set -euo pipefail

VERSION="${1:?usage: tool/release.sh X.Y.Z}"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || { echo "Not a SemVer version: $VERSION" >&2; exit 1; }

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PKG="$ROOT/packages/joachim_ui"
TAG="v$VERSION"

cd "$ROOT"
git diff --quiet && git diff --cached --quiet || { echo "Commit or stash your changes first." >&2; exit 1; }
git rev-parse "$TAG" >/dev/null 2>&1 && { echo "Tag $TAG already exists." >&2; exit 1; }

# Unreleased section must not be empty
UNRELEASED="$(awk '/^## \[Non publié\]/{f=1;next} /^## \[/{f=0} f' "$PKG/CHANGELOG.md" | grep -v '^\s*$' || true)"
[[ -n "$UNRELEASED" ]] || { echo "The [Non publié] section of CHANGELOG.md is empty: describe the changes first." >&2; exit 1; }

dart run tool/generate.dart

# perl -i works the same on macOS and Linux (unlike sed -i)
perl -pi -e "s/^version: .*/version: $VERSION/" "$PKG/pubspec.yaml"
TODAY="$(date +%Y-%m-%d)"
perl -CSD -Mutf8 -pi -e "s/^## \\[Non publié\\]\$/## [Non publié]\n\n## [$VERSION] - $TODAY/" "$PKG/CHANGELOG.md"

git add -A
git commit -m "release: joachim_ui $VERSION"
git tag -a "$TAG" -m "joachim_ui $VERSION"
echo "Ready. Publish with: git push && git push origin $TAG"
