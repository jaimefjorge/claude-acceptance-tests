#!/usr/bin/env bash
set -euo pipefail

# install.sh — Copy the acceptance test framework into an existing project.
# Usage: bash install.sh [target-directory]
#   target-directory defaults to the current directory.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-.}"

# Resolve to absolute path
TARGET="$(cd "$TARGET" && pwd)"

echo "Installing claude-acceptance-tests into: $TARGET"
echo ""

# 1. Copy the skill
SKILL_DEST="$TARGET/.claude/skills/run-acceptance-test"
mkdir -p "$SKILL_DEST"
cp "$SCRIPT_DIR/.claude/skills/run-acceptance-test/SKILL.md" "$SKILL_DEST/SKILL.md"
echo "[ok] Copied skill to .claude/skills/run-acceptance-test/SKILL.md"

# 2. Create test directories
mkdir -p "$TARGET/tests/spec"
mkdir -p "$TARGET/tests/acceptance"
mkdir -p "$TARGET/tests/fixtures"
mkdir -p "$TARGET/tests/results"
echo "[ok] Created tests/{spec,acceptance,fixtures,results}/ directories"

# 3. Copy framework spec
cp "$SCRIPT_DIR/tests/spec/FRAMEWORK_SPEC.md" "$TARGET/tests/spec/FRAMEWORK_SPEC.md"
echo "[ok] Copied framework spec to tests/spec/FRAMEWORK_SPEC.md"

# 4. Copy sample test (only if no acceptance tests exist yet)
if [ -z "$(ls -A "$TARGET/tests/acceptance/" 2>/dev/null)" ]; then
  cp "$SCRIPT_DIR/tests/acceptance/01-sample-public-pages.md" "$TARGET/tests/acceptance/01-sample-public-pages.md"
  echo "[ok] Copied sample test to tests/acceptance/01-sample-public-pages.md"
else
  echo "[skip] tests/acceptance/ already has files — skipping sample test copy"
fi

# 5. Add tests/results/ to .gitignore if not already there
GITIGNORE="$TARGET/.gitignore"
if [ -f "$GITIGNORE" ]; then
  if ! grep -q "tests/results" "$GITIGNORE"; then
    echo "" >> "$GITIGNORE"
    echo "# Acceptance test results" >> "$GITIGNORE"
    echo "tests/results/" >> "$GITIGNORE"
    echo "[ok] Added tests/results/ to .gitignore"
  else
    echo "[skip] tests/results/ already in .gitignore"
  fi
else
  echo "# Acceptance test results" > "$GITIGNORE"
  echo "tests/results/" >> "$GITIGNORE"
  echo "[ok] Created .gitignore with tests/results/"
fi

echo ""
echo "Done! Next steps:"
echo ""
echo "  1. Add the Playwright MCP server to your .mcp.json:"
echo ""
echo '     {'
echo '       "mcpServers": {'
echo '         "playwright": {'
echo '           "command": "npx",'
echo '           "args": ["@anthropic-ai/playwright-mcp@latest"]'
echo '         }'
echo '       }'
echo '     }'
echo ""
echo "  2. Edit tests/acceptance/01-sample-public-pages.md for your app"
echo "     (or write your own test files)"
echo ""
echo "  3. In Claude Code, run:  /run-acceptance-test 1"
echo ""
