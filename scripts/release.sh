#!/bin/bash
# Build, sign and publish a ClipMac release.
#
# Usage: scripts/release.sh <version> "<release notes>"
#   e.g. scripts/release.sh 1.0.8 "- Fixed something"
#
# Needs on this Mac:
#   - "ClipMac Signing" code signing certificate in the login keychain
#   - Sparkle EdDSA key (account "clipmac") in the login keychain
#   - gh logged in, and the tap repo checked out at $TAP_DIR
set -euo pipefail

VERSION="${1:?version required, e.g. 1.0.8}"
NOTES="${2:?release notes required}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${BUILD_DIR:-$ROOT/../build}"
OUT_DIR="${OUT_DIR:-$ROOT/../release}"
TAP_DIR="${TAP_DIR:-$ROOT/../tap}"
REPO="Sadulla-Dev/ClipMac"
SIGN_ID=$(security find-identity -p codesigning | awk '/"ClipMac Signing"/ {print $2; exit}')
[ -n "$SIGN_ID" ] || { echo "ClipMac Signing certificate not found"; exit 1; }
SPARKLE_BIN="$BUILD_DIR/SourcePackages/artifacts/sparkle/Sparkle/bin"

# Build number: 1.2.3 -> 10203
IFS=. read -r MAJ MIN PAT <<< "$VERSION"
BUILD=$((MAJ * 10000 + MIN * 100 + PAT))

cd "$ROOT"
sed -i '' -E "s/MARKETING_VERSION = [0-9.]+;/MARKETING_VERSION = $VERSION;/; s/CURRENT_PROJECT_VERSION = [0-9]+;/CURRENT_PROJECT_VERSION = $BUILD;/" ClipMac.xcodeproj/project.pbxproj

echo "==> Building $VERSION ($BUILD)"
xcodebuild -project ClipMac.xcodeproj -scheme ClipMac -configuration Release \
  -derivedDataPath "$BUILD_DIR" CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual \
  DEVELOPMENT_TEAM="" ENABLE_HARDENED_RUNTIME=NO ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO \
  build | grep -E "error:|BUILD (SUCCEEDED|FAILED)"

APP="$BUILD_DIR/Build/Products/Release/ClipMac.app"
cp LICENSE "$APP/Contents/Resources/LICENSE"
codesign --force --deep --preserve-metadata=entitlements,flags -s "$SIGN_ID" "$APP"
codesign -v --deep --strict "$APP"

echo "==> Packaging"
rm -rf "$OUT_DIR" && mkdir -p "$OUT_DIR"
ditto -c -k --sequesterRsrc --keepParent "$APP" "$OUT_DIR/ClipMac.zip"
SHA=$(shasum -a 256 "$OUT_DIR/ClipMac.zip" | cut -d' ' -f1)
LENGTH=$(stat -f%z "$OUT_DIR/ClipMac.zip")
ED_SIG=$("$SPARKLE_BIN/sign_update" --account clipmac -p "$OUT_DIR/ClipMac.zip")
URL="https://github.com/$REPO/releases/download/v$VERSION/ClipMac.zip"
PUBDATE=$(LC_ALL=C date -u "+%a, %d %b %Y %H:%M:%S +0000")

echo "==> Updating appcast.xml"
python3 - "$VERSION" "$BUILD" "$URL" "$LENGTH" "$ED_SIG" "$PUBDATE" "$NOTES" <<'EOF'
import sys, html
version, build, url, length, sig, pubdate, notes = sys.argv[1:]
items = "".join(f"<li>{html.escape(l.lstrip('- ').strip())}</li>" for l in notes.splitlines() if l.strip())
item = f"""    <item>
      <title>Version {version}</title>
      <pubDate>{pubdate}</pubDate>
      <sparkle:version>{build}</sparkle:version>
      <sparkle:shortVersionString>{version}</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>14.0</sparkle:minimumSystemVersion>
      <description><![CDATA[<ul>{items}</ul>]]></description>
      <enclosure url="{url}" length="{length}" type="application/octet-stream" sparkle:edSignature="{sig}"/>
    </item>
"""
p = "appcast.xml"
s = open(p).read()
s = s.replace("    <title>ClipMac</title>\n", "    <title>ClipMac</title>\n" + item, 1)
open(p, "w").write(s)
EOF

echo "==> Publishing"
git add -A
git commit -q -m "ClipMac $VERSION"
git push -q
gh release create "v$VERSION" "$OUT_DIR/ClipMac.zip" --repo "$REPO" --target main --title "ClipMac $VERSION" \
  --notes "$NOTES

Update: ClipMac Settings > General > Check Now, or \`brew upgrade --cask clipmac\`"

echo "==> Updating Homebrew tap"
cd "$TAP_DIR"
git pull -q
sed -i '' -E "s/version \"[0-9.]+\"/version \"$VERSION\"/; s/sha256 \"[0-9a-f]+\"/sha256 \"$SHA\"/" Casks/clipmac.rb
git commit -qam "clipmac $VERSION"
git push -q

echo "==> Done: ClipMac $VERSION"
