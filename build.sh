#!/usr/bin/env bash
# Build the distributable .plugin from the skill in this repo.
#
#   ./build.sh            -> dist/prototyping-project-setup-wizard.plugin
#   ./build.sh /some/dir  -> writes the .plugin into /some/dir
#
# The .plugin is a build artifact (gitignored). Attach it to a GitHub Release.
# The plugin version is read from the skill's `version:` frontmatter, so the
# two can never drift — bump the skill, rebuild, and the manifest follows.
set -euo pipefail

NAME="prototyping-project-setup-wizard"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL="$ROOT/skills/$NAME/SKILL.md"
OUT_DIR="${1:-$ROOT/dist}"

[ -f "$SKILL" ] || { echo "error: skill not found at $SKILL" >&2; exit 1; }

# Read version from the skill frontmatter (single source of truth).
VERSION="$(sed -n 's/^version:[[:space:]]*//p' "$SKILL" | head -n1)"
[ -n "$VERSION" ] || { echo "error: no 'version:' in $SKILL" >&2; exit 1; }

# Read the description for the manifest (kept in sync with the skill).
DESC="$(python3 - "$SKILL" <<'PY'
import re,sys
fm=re.match(r"^---\n(.*?)\n---\n",open(sys.argv[1]).read(),re.DOTALL).group(1)
m=re.search(r'(?ms)^description:\s*"(.*?)"\s*$',fm)
print((m.group(1) if m else "").replace('"','\\"'))
PY
)"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
PKG="$STAGE/$NAME"
mkdir -p "$PKG/.claude-plugin" "$PKG/skills/$NAME"

cp "$SKILL" "$PKG/skills/$NAME/SKILL.md"
[ -f "$ROOT/README.md" ] && cp "$ROOT/README.md" "$PKG/README.md"

cat > "$PKG/.claude-plugin/plugin.json" <<JSON
{
  "name": "$NAME",
  "version": "$VERSION",
  "description": "$DESC",
  "author": { "name": "Tylen St Hilaire" },
  "keywords": ["scaffolding", "prototyping", "agents-md", "conventions", "setup", "bootstrap"]
}
JSON

# Validate before zipping.
python3 - "$PKG" <<'PY'
import json,re,os,sys
base=sys.argv[1]; ok=True
def chk(c,m):
    global ok; print(("[PASS] " if c else "[FAIL] ")+m); ok=ok and c
pj=json.load(open(f"{base}/.claude-plugin/plugin.json"))
chk(re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", pj.get("name","")) is not None, "name is kebab-case")
chk(re.fullmatch(r"\d+\.\d+\.\d+", pj.get("version","")) is not None, f"version is semver ({pj.get('version')})")
sm=f"{base}/skills/{pj['name']}/SKILL.md"; t=open(sm).read()
chk(os.path.isfile(sm), "SKILL.md present")
chk(t.count("```")%2==0, "code fences balanced")
chk(t.count("```python")==1, "embedded validator present")
fm=re.match(r"^---\n(.*?)\n---\n",t,re.DOTALL).group(1)
chk("[[" not in fm, "no vault wikilinks in frontmatter")
sys.exit(0 if ok else 1)
PY

mkdir -p "$OUT_DIR"
PLUGIN="$OUT_DIR/$NAME.plugin"
( cd "$PKG" && zip -rq "/tmp/$NAME.plugin" . -x "*.DS_Store" )
cp "/tmp/$NAME.plugin" "$PLUGIN"
rm -f "/tmp/$NAME.plugin"

echo "built $PLUGIN (v$VERSION)"
