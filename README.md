# claude-acceptance-tests

A **markdown-driven acceptance test framework** powered by [Claude Code](https://docs.anthropic.com/en/docs/claude-code) and [Playwright MCP](https://github.com/anthropics/playwright-mcp). Write tests in plain English as structured markdown files, and let Claude execute them in a real browser. No test runner, no boilerplate, no selectors to maintain.

## Prerequisites

1. **[Claude Code](https://docs.anthropic.com/en/docs/claude-code)** installed and working
2. **[Playwright MCP server](https://github.com/anthropics/playwright-mcp)** configured in your project's `.mcp.json` (see [MCP Setup](#mcp-setup))
3. **Your application running** locally (or a deployed URL to test against)

## Quick Start

### Option A: Install script

```bash
# From your project root:
bash /path/to/claude-acceptance-tests/install.sh .
```

This copies the skill, framework spec, and sample test into your project. Then add the Playwright MCP server to your `.mcp.json` (see below).

### Option B: Manual setup

1. Copy `.claude/skills/run-acceptance-test/` into your project's `.claude/skills/`
2. Copy `tests/spec/FRAMEWORK_SPEC.md` into your project's `tests/spec/`
3. Create `tests/acceptance/` for your test files
4. Add Playwright MCP to your `.mcp.json`

### MCP Setup

Add this to your project's `.mcp.json` (create it if it doesn't exist):

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["@anthropic-ai/playwright-mcp@latest"]
    }
  }
}
```

See `.mcp.json.example` in this repo for reference.

## Writing Tests

Tests are markdown files in `tests/acceptance/` with this structure:

```markdown
# Test: Descriptive Name

## Metadata
- **Priority**: critical | high | medium | low
- **Area**: auth | dashboard | settings | public | api
- **Requires Auth**: yes | no
- **Estimated Duration**: fast (<30s) | medium (<2min) | slow (>2min)

## Preconditions
- Application is running at `http://localhost:3000`

## Steps

### Step 1: Load the home page
**Action**: Navigate to `http://localhost:3000/`.
**Expected**: The page loads with a visible navigation bar and hero content.

### Step 2: Click the About link
**Action**: Click the "About" link in the navigation bar.
**Expected**: The browser navigates to `/about`. The page displays a heading with "About".

## Success Criteria
- All pages loaded without errors
- No console errors were logged
```

### Key conventions

- **One scenario per file.** Each file tests one cohesive user journey.
- **Number files for ordering**: `01-public-pages.md`, `02-auth-flow.md`, etc.
- **Each step has Action + Expected.** Action = what Claude does. Expected = what Claude verifies.
- **Use semantic descriptions, not selectors.** Say "Click the Sign In button" not "Click `#btn-signin`".
- **Be explicit about success.** Say "the page displays a heading reading 'Dashboard'" not "the page loads correctly".

See `tests/spec/FRAMEWORK_SPEC.md` for the full specification.

## Running Tests

In Claude Code, use the skill:

```
/run-acceptance-test 1          # Run test 01-*.md
/run-acceptance-test all        # Run all tests in order
/run-acceptance-test auth       # Run tests matching "auth" keyword
```

Or just ask Claude:

> Run the acceptance test in tests/acceptance/01-sample-public-pages.md

### What happens

1. Claude reads the test markdown and understands all steps
2. Claude opens a browser via Playwright MCP and executes each step
3. After each action, Claude takes an accessibility snapshot to verify the expected outcome
4. Claude reports PASS/FAIL per step with evidence (screenshots on failure)
5. Results are saved to `tests/results/YYYY-MM-DD-HH-MM/summary.md`

## Example Walkthrough

The included sample test (`tests/acceptance/01-sample-public-pages.md`) validates basic public pages for a web app running at `http://localhost:3000`:

1. Loads the home page and checks for a nav bar
2. Checks the browser console for errors
3. Clicks the "About" link and verifies navigation
4. Checks the footer is present
5. Navigates to a non-existent URL and verifies a 404 page

This gives you a template to copy and adapt for your own app.

## Why This Approach

| Traditional E2E Tests | Claude + Markdown |
|---|---|
| Brittle CSS selectors | Claude uses accessibility snapshots -- resilient to UI changes |
| Complex setup (Node, config, CI) | Zero setup -- just markdown files and Claude |
| Binary pass/fail | Nuanced judgment -- Claude can flag "works but looks broken" |
| Hard to write for non-devs | Anyone can write a test in English |
| Debugging = stack traces | Debugging = Claude's narration + screenshots |

## License

MIT
