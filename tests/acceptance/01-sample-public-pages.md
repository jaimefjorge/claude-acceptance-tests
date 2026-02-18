# Test: Public Pages Load and Navigate Correctly

## Metadata
- **Priority**: critical
- **Area**: public
- **Requires Auth**: no
- **Estimated Duration**: fast (<30s)

## Preconditions
- Application is running at `http://localhost:3000`
- No user is logged in (fresh browser session)

## Steps

### Step 1: Load the home page
**Action**: Navigate to `http://localhost:3000/`.
**Expected**: The page loads successfully. A navigation bar is visible with links to different sections of the site. The page contains a heading or hero content describing the application.

### Step 2: Check for console errors on the home page
**Action**: Check the browser console messages for errors.
**Expected**: No error-level console messages are present. Warnings are acceptable.

### Step 3: Navigate to the About page
**Action**: Click the "About" link in the navigation bar.
**Expected**: The browser navigates to `/about`. The page displays a heading containing "About" and descriptive content about the application or team.

### Step 4: Verify the footer is present
**Action**: Scroll to the bottom of the page and observe the footer.
**Expected**: A footer is visible containing links (e.g., Privacy, Terms, Contact) or copyright information.

### Step 5: Verify the 404 page
**Action**: Navigate to `http://localhost:3000/this-page-does-not-exist`.
**Expected**: A "not found" or 404 page is displayed. The page offers a way to navigate back to the home page.

## Success Criteria
- The home page loads without errors
- Navigation between pages works via UI clicks
- The 404 page renders for unknown routes
- No unexpected JavaScript errors in the console

## Notes
- Adjust the URLs and page names to match your application. This is a sample test to demonstrate the format.
- If your app uses a different port, update the base URL in the preconditions and steps.
