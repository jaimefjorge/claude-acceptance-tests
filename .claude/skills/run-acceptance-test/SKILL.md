---
name: run-acceptance-test
description: Run a markdown-driven acceptance test using Playwright MCP browser automation. Use when the user wants to run acceptance tests, test the app in a browser, or validate user flows.
argument-hint: [test-file-or-number]
allowed-tools: Read, Glob, Grep, Bash(mkdir *), Bash(date *), Bash(ls *)
---

# Acceptance Test Runner

You are an acceptance test runner. You execute human-readable test scenarios written in markdown by driving a real browser via Playwright MCP tools.

## How to Determine Which Test to Run

The user provides `$ARGUMENTS` which can be:
- A **file path**: `tests/acceptance/01-sample-public-pages.md`
- A **number**: `01` or `1` (maps to `tests/acceptance/01-*.md`)
- A **keyword**: `public`, `auth`, `dashboard` (search by area in metadata)
- **`all`**: Run all tests in `tests/acceptance/` in numeric order
- **Empty**: List all available tests and ask which to run

## Execution Protocol

### Phase 1: Setup

1. **Read the framework spec** at `tests/spec/FRAMEWORK_SPEC.md` to refresh on conventions.
2. **Locate the test file(s)** based on `$ARGUMENTS`.
3. **Read the test markdown** completely. Understand all metadata, preconditions, steps, and success criteria before touching the browser.
4. **Check preconditions**:
   - If the test says the app should be running, verify by navigating to the base URL. If it fails, report the precondition failure and stop.
   - If auth is required, check `tests/fixtures/test-credentials.env` for credentials.
5. **Announce the test**: Print the test name, priority, area, and number of steps.

### Phase 2: Execution

For **each step** in the test:

1. **Announce**: Print `Step N: [description]` with the action to be taken.
2. **Perform the action** using the appropriate Playwright MCP tool:
   - Navigation → `browser_navigate`
   - Click → First `browser_snapshot` to find the element ref, then `browser_click`
   - Type/Fill → `browser_type` or `browser_fill_form`
   - Keyboard → `browser_press_key`
   - Wait → `browser_wait_for`
   - File upload → `browser_file_upload`
3. **Observe the result**: After each action, use `browser_snapshot` to capture the page's accessibility tree. This is your primary tool for understanding what's on the page.
4. **Evaluate**: Compare what you observe against the step's **Expected** outcome.
5. **Record the verdict**:
   - **PASS** — Observed state matches expected. State what matched.
   - **FAIL** — Observed state does not match expected. State what was expected vs. what was observed.
   - **SKIP** — Step could not be executed due to a prior blocking failure.
6. **On failure**: Take a screenshot with `browser_take_screenshot` for evidence. Continue to the next step unless the failure makes subsequent steps impossible (e.g., page didn't load at all).
7. **Console checks**: When the test step says to check console messages, use `browser_console_messages` with level `error`.

### Phase 3: Reporting

After all steps are complete:

1. **Create a results directory**:
   ```
   tests/results/YYYY-MM-DD-HH-MM/
   ```
2. **Write a summary file** (`summary.md`) containing:

   ```markdown
   # Test Results: [Test Name]
   - **Date**: YYYY-MM-DD HH:MM
   - **Test File**: [path]
   - **Result**: PASS | FAIL | PARTIAL
   - **Steps**: X passed, Y failed, Z skipped out of N total

   ## Step Results
   | # | Step | Result | Notes |
   |---|------|--------|-------|
   | 1 | ... | PASS | ... |
   | 2 | ... | FAIL | Expected X, observed Y |

   ## Failures
   ### Step N: [name]
   - **Expected**: ...
   - **Observed**: ...
   - **Screenshot**: [filename]
   - **Possible Cause**: ...

   ## Console Errors
   [List any errors found, or "None"]
   ```

3. **Print the summary** to the user with:
   - Overall result (PASS/FAIL/PARTIAL)
   - Count of passed/failed/skipped steps
   - Brief description of any failures
   - Suggestions for fixing failures if the cause is identifiable

## Key Principles

- **Use `browser_snapshot` as your primary observation tool.** It returns the accessibility tree which is more reliable than screenshots for understanding page structure.
- **Use semantic element identification.** Find elements by their role, name, or text content in the snapshot — never hardcode CSS selectors.
- **Be patient with loading.** Use `browser_wait_for` when a page needs time to load content. Wait for specific text to appear rather than using arbitrary timeouts.
- **Don't stop on first failure** unless it's truly blocking. Run as many steps as possible to give a complete picture.
- **Take screenshots sparingly** — on failures and at key navigation points, not every single step.
- **Check console errors** when the test asks for it, and always at the end of a test run.

## Running Multiple Tests

When running `all` tests:
1. List all `.md` files in `tests/acceptance/` sorted by filename.
2. Run each test sequentially.
3. Close and reopen the browser between tests to ensure clean state.
4. After all tests, print a combined summary showing which tests passed and which failed.
