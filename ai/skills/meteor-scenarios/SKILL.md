---
name: meteor-scenarios
description: Write webship-js scenarios for an app of the Meteor framework in the Webship Workspace from phrases that exist — the Meteor step pack's steps by area (the account menu of the standard login buttons and its forms and messages, who is signed in, the reset-password mail and its link, the live connection lost and back, the data of the page and the server's answers, the documents the page holds, server methods with their answers and refusals, changes from another browser, the production mode), the handles of the users registry, the traps found on a real app, and three features that pass on an app built with the test app and the default accounts. Use when writing or fixing a scenario for a Meteor app, choosing a step for the account menu, a change or a server method, or turning a manual check of a role or of live data into a feature.
---

# meteor-scenarios

Scenarios for an app built with the Meteor plugin (`bash cmd-meteor-project.sh <site> --install --add-users`, the
skeleton of the framework's tool with the test app of the step pack, built for production) in a container-based
workspace (DDEV by default), tested with webship-js and `@webship-js/meteor-steps` once
`bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists in the pack or in webship-js; a
scenario names no platform.

## The accounts

Sign in by a handle of the users registry in `cucumber.js`: `administrator` (adds tasks, deletes every task), `editor`
(adds tasks, deletes its own) and `viewer` (reads). Never write a password; never create or delete an account in a
suite.

## The session and the account menu

```gherkin
Given I am a logged in user with the "editor" user
Given I am an anonymous user
When I go to the homepage
When I log in as "viewer" with the login form
When I log in with the username "viewer" and the password "wrong-password"
Then I should see the account error message "Something went wrong. Please check your credentials."
Then I should be logged in as "editor"
Then I should not be logged in
When I log out
When I open the account menu
Then the account menu should offer "Sign out"
But the account menu should not offer "Create account"
When I choose "Create account" in the account menu
And I fill in "Username" with "someone-new"
And I send the account form
Then I should see the account information message "Password changed"
```

## The mail of the accounts

```gherkin
When I choose "Forgot password" in the account menu
And I fill in "Email" with "editor@example.com"
And I send the account form
Then I should see the account information message "Email sent"
And an email should be sent to "editor" with the subject "How to reset your password on Tasks"
When I open the "reset-password" link in the email to "editor"
And I fill in "New password" with "..."
Then no email should be sent to "nobody@example.org"
```

## The live connection and the data of the page

```gherkin
Then the app should be connected to the server
When I wait for the data of the page
Then the data of the page should be ready
When the connection to the server is lost
Then the app should not be connected to the server
And my changes should be waiting for the server
When the connection to the server comes back
When I wait for the server to answer
Then my changes should not be waiting for the server
Then the page should hold 1 document of "tasks" with "text" "Webship test added"
Then the page should not have reloaded
Then the app should run in production mode
```

## Server methods

```gherkin
When I call the server method "tasks.insert" with:
  """
  ["Webship test call"]
  """
Then the server method should succeed
Then the server method should answer "1"
Then the server should refuse the call with "You may not change the tasks."
When I call the server method "webship-test.fail"
Then the server should refuse the call with "Internal server error"
When "administrator" calls the server method "tasks.insert" in another browser with:
  """
  ["Webship test from another browser"]
  """
```

## Traps found on a real app

- The account menu is a link ("Sign in ▾"), not a button: open it with `I open the account menu`; its forms are sent
  with `I send the account form`.
- A wrong password and an unknown account get the same message, and the forgot-password form says "Email sent" for
  any address (it mails only an address an account has).
- The reset-password link is read when the app starts: the pack loads it anew. A reset signs the account in and ends
  its other sessions; set the same password again.
- A change shows at once, then the server keeps it or undoes it: wait for the server's answer before you read what
  stayed. A refused task shows, then goes, and the page shows the reason.
- The delete buttons are named "Delete <the task>": press them by that name.

## Examples

- [`examples/session.feature`](examples/session.feature): the account menu, its refusals, who is signed in, signing out.
- [`examples/live.feature`](examples/live.feature): a change kept, a change made while the connection is lost, a change the server undoes, a change from another browser.
- [`examples/methods.feature`](examples/methods.feature): server methods with their answers and refusals, and who may delete a task.

Copy them into `tests/features/` of a project of an app built with `--install --add-users` and run them:

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/session.feature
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
- **For Meteor.** Start with `ch07-waiting-dynamic-content.md` (waiting on the app's own signals, never on the clock),
  `ch10-authentication-authorization.md` (logins, refusals and what each role may do) and
  `ch06-form-testing-recipes.md` (the fields, messages and buttons of a form).
