---
name: ant-design-scenarios
description: Write webship-js scenarios for an app of the Ant Design component set in the Webship Workspace from phrases that exist — the step pack's steps by area (form items and their validation, select boxes, cascading selects, date and time pickers, tables with sort, filter, search, pagination, selection and row actions, windows, drawers and questions, pop-up messages and notices, tabs, navigation menus, uploads), the traps found on a real app, and three features that pass on an app built with the test app. Use when writing or fixing a scenario for such an app, choosing a step for a component, or turning a manual check of a page into a feature.
---

# ant-design-scenarios

Scenarios for an app built with the Ant Design plugin (`bash cmd-ant-design-project.sh <site> --install`, the test app
of the step pack) in a container-based workspace (DDEV by default), tested with webship-js and
`@webship-js/ant-design-steps` once `bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists
in the pack or in webship-js; a scenario names no platform.

## No accounts

The test app has no accounts: a scenario opens a page of it (`Given I am on "/#/users"`). Never create an account in a
suite.

## Form items

```gherkin
When I enter "ada" in the "User name" form item
When I check "I accept the terms"
When I press "Register"
Then the "User name" form item should report "Please enter a user name."
Then the "User name" form item should report no problem
Then the "Email" form item should be invalid
Then the "Website" form item should warn "This does not look like a web address."
Then the "User name" form item should be required
Then the "User name" form item should have the help text "Three letters or more."
Then the "Create an account" form should have 7 invalid items
```

## Select boxes, cascading selects and pickers

```gherkin
When I choose "Banana" in the "Fruit" select box
When I choose "Design, Research" in the "Teams" select box
When I search "an" in the "Fruit" select box
Then the "Fruit" select box should offer "Mango"
Then the "Fruit" select box should offer nothing
Then "Atlantis" should be disabled in the "Country" select box
When I remove "Research" from the "Teams" select box
When I clear the "Fruit" select box
When I choose "Europe / Germany / Berlin" in the "Delivery address" cascading select
Then "Antarctica" should be disabled in the "Delivery address" cascading select
When I set the "Delivery date" date picker to "2026-12-24"
When I pick the day "2027-02-14" in the calendar of the "Delivery date" date picker
When I set the "Trip dates" date range picker to "2026-12-24" and "2026-12-31"
When I set the "Meeting time" time picker to "09:30"
Then the "Delivery address" cascading select should show "Europe / Germany / Berlin"
Then the "Delivery date" date picker should be empty
```

## Tables

```gherkin
When I sort the "Team members" table by "Age"
When I sort the "Team members" table by "Name" in descending order
Then the "Team members" table should be sorted by "Age" in ascending order
Then the "Team members" table should not be sorted
When I filter the "City" column of the "Team members" table by "London, Sydney"
When I search the "Name" column of the "Team members" table for "lovelace"
When I reset the filter of the "City" column of the "Team members" table
Then the "City" column of the "Team members" table should be filtered
Then the "Team members" table should show 10 rows
Then the "Age" column of the "Team members" table should start with "21, 25, 26"
Then every row of the "Team members" table should have "London" in the "City" column
Then the "Team members" table should have a row with "Ada Lovelace"
When I press "Delete" in the row of "Ada Lovelace" in the "Team members" table
When I select the rows of "Ada Lovelace, Ben Stone" in the "Team members" table
When I select every row of the page in the "Team members" table
Then 2 rows of the "Team members" table should be selected
When I go to page 2 of the "Team members" table
When I go to the next page of the "Team members" table
Then the "Team members" table should be on page 2
When I show 5 rows per page in the "Team members" table
Then the pagination of the "Team members" table should say "25 users"
```

## Windows, drawers, questions, messages and notices

```gherkin
When I open the "Edit profile" window with the "Edit profile" button
When I open the "Filters" drawer with the "Open filters" button
Then the "Edit profile" window should be open
Then the "Filters" drawer should read "Filters narrow the list of projects."
When I press "Save" in the "Edit profile" window
When I close the "Edit profile" window with Escape
When I close the "Filters" drawer with a click outside it
Then the focus should be in the "Edit profile" window
Then the question "Delete the project?" should be asked
Then the question "Delete the project?" should say "The project and its files will be removed."
When I answer "Keep it" to the question "Delete the project?"
Then the success message "Changes saved" should pop up
Then the message "Changes saved" should go away by itself
Then no message should pop up
Then the info notice "New comment" should pop up saying "Ada commented on your post."
Then the notice "Backup failed" should stay until it is closed
When I close the notice "Backup failed"
When I press "Accept" in the notice "Invitation"
```

## Tabs, menus and uploads

```gherkin
When I go to the "Billing" tab
Then the "Billing" tab should be the current one
Then the "Archive" tab should be unavailable
Then the content of the "Billing" tab should read "The plan is free."
Then the tab bar of "General" should list "General, Billing, Members, Archive"
When I add a tab to the tab bar of "Draft 1"
When I close the "Draft 1" tab
When I choose "Settings > Profile" in the "Main menu" navigation menu
Then "Profile" should be the selected entry of the "Main menu" navigation menu
When I expand the "Files" submenu of the "Main menu" navigation menu
Then the "Settings" submenu of the "Main menu" navigation menu should be collapsed
Then "Settings > Billing" should be unavailable in the "Main menu" navigation menu
Then the "Top menu" navigation menu should list "Home, Help"
When I upload "notes.txt, report.pdf" with the "Select files" button
When I upload "report.pdf" with the "Click or drag files here to upload" drop area
Then the file "notes.txt" should be uploaded
Then the file "fail-notes.txt" should have failed to upload
Then the file "picture.png" should not be in the upload list
Then the upload list should hold 2 files
When I remove the file "notes.txt" from the upload list
```

## Traps found on a real app

- A button with an icon has the icon's label in its accessible name ("upload Select files"): the pack's steps find a
  button by its name or its text alone; webship-js's `I press "…"` finds it by its text.
- A form reports its rules once it is sent or once a field changes; a warning does not make a form item invalid.
- A select box renders only the options in view; a cascading select opens a level with a click, and only the last
  level chooses.
- A message goes away after about three seconds: check it right after the action.
- A column header that sorts goes ascending, descending, then back to no order.
- The selected entry of a menu, the status of an uploaded file and a filter in use carry no ARIA state: the pack reads
  the classes the components set for them.
- A file the server refuses makes the browser log the failed request: its scenario carries `@js-off`.

## Examples

- [`examples/form.feature`](examples/form.feature): the rules of a sign-up form, a warning, a valid form sent, reset.
- [`examples/table.feature`](examples/table.feature): pages, sort, filter, search, selection, a row action that asks first.
- [`examples/windows.feature`](examples/windows.feature): a window with a form, three ways to close, a drawer, questions.

Copy them into `tests/features/` of a project of an app built with `--install` and run them:

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/table.feature
```

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For apps of a component set.** Start with `ch06-form-testing-recipes.md` (form items and their validation),
  `ch09-table-list-testing.md` (sorting, filtering and pagination) and `ch07-waiting-dynamic-content.md` (waiting on the
  components' own states, never on the clock).
