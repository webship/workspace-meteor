# @webship.co/workspace-meteor

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-meteor) · [GitHub](https://github.com/webship/workspace-meteor) · [Issues](https://github.com/webship/workspace-meteor/issues) · [Releases](https://github.com/webship/workspace-meteor/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Meteor for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a real app of
Meteor, the full-stack JavaScript framework, in containers (the skeleton the framework's own tool makes, and the test
app of the step pack: the standard login buttons, roles, a shared task list with its server methods and the mail of
the accounts, built for production), a tool that runs the framework's tool and its npm on an app, the default
accounts in their roles, the [Meteor step pack](https://github.com/webship/meteor-steps) wired into the workspace's
testing setup, and its AI items (two agents, a skill, a command and two prompts), each listed in the workspace folder
of its kind.

The workspace is container-based (DDEV by default): a Meteor app is a row like any other, so the row menus the core
draws (start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its apps with a file of its
own (`.ddev/config.meteor.yaml`), so the Tests menu of the row offers the plugin's test users (see
[The default accounts](#the-default-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its app the way the
workspace's other JavaScript framework plugins do: a generic project whose web container serves the app as a daemon.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-meteor --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate meteor --with-needs                        # plugins.meteor in settings.yml
bash core/scripts/plugins.sh --install meteor                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure meteor                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require meteor --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove meteor` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-meteor-project.sh`, `cmd-tools-meteor-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `meteor-site-builder`, `meteor-tester` | `ai-agents/` |
| The skill `meteor-scenarios` | `ai-skills/` |
| The command `/meteor-test` | `ai-commands/` |
| The prompts `meteor-build-and-test`, `meteor-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate meteor --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install meteor
```

Everything the builder runs for an app runs in containers, through the container tool the workspace already needs:
the framework's tool (downloaded into the project from the framework's own address, with its own Node.js and MongoDB
server) and npm (which fetches the test app from the step pack's package) run in the web container. The plugin asks for
no command of its own on the machine. Its apps run on DDEV, the workspace's default runtime; the builder does not offer
the other runtimes of the workspace yet.

An app is one web container, capped at 2 GB (the production build needs about 1 GB; the app and its database then use
about 300 MB). The framework's tool takes about 2.4 GB of disk in the project (a 500 MB download).

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-meteor-project.sh` | The builder, in the Build list as **Meteor (the framework's skeleton, with the test app)**, installed into every sites folder |
| `commands/cmd-tools-meteor-cli.sh` | The framework's tool and the run of an app: what the app is, a command of the tool, its npm, a new production build, a restart, its log, what it holds, the default accounts |
| `scripts/functions/fun-meteor.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_meteor_users`, `add_meteor_users`, `cancel_meteor_users`, `testing_configure_meteor`) |
| `scripts/args/arg-meteor.sh`, `arg-meteor-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature an app gets when testing is set up |
| `ai/agents/meteor-site-builder.md` | The agent that builds and maintains apps with these commands |
| `ai/agents/meteor-tester.md` | The agent that writes and runs scenarios with the Meteor step pack |
| `ai/skills/meteor-scenarios/` | The skill: the step pack's phrases by area, the traps found on a real app, three example features |
| `ai/commands/meteor-test.md` | The slash command `/meteor-test <site>`: set up, match every step, run, report |
| `ai/prompts/meteor-build-and-test.md`, `meteor-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Meteor here |
| `features/meteor.feature` | Scenarios for the dashboard's own browser suite |

The test app itself (`site/` of `@webship-js/meteor-steps`) is not copied here: the builder takes it from the step
pack's package at the release line it pins (`^2.0.0`), so the app the workspace builds is the one the pack's CI proves.
`METEOR_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a CMS

A framework ships no fixed screens, and DDEV has no project type for this one. The plugin keeps the shape of the
reference and changes only this:

| | WordPress (the reference) | Meteor |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=generic --webserver-type=generic`, no database container |
| Recognised by | The DDEV project type | The file `.ddev/config.meteor.yaml`: the app and its database as daemons of the web container, the router's port, the release, and the plugin's claim on the project |
| Getting the code | `wp core download` | The framework's tool from its own download into the project, then `meteor create --blaze` in the web container |
| Install | `wp core install` | `--install` adds the test app of the step pack (the accounts and roles packages, the account menu, the task list and its server methods, the mail settings), then `meteor build` and the packages of its server |
| Database | MariaDB | The MongoDB server the framework's tool ships, a daemon of the web container |
| Accounts | WP-CLI | A file only its owner reads, which the server of the test app applies at startup and deletes (never on a command line) |
| Mail | Mailpit | The same: the app's `MAIL_URL` is the project's Mailpit |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core offers the plugin's test users (`meteor`) |

No public domain and no account anywhere: the app answers at `https://<name>.ddev.site` through the container tool's
router. Meteor is under the MIT licence.

## Users and roles

The accounts the plugin makes in the test app, the ones a scenario signs in as, each with a role of the `roles` package.

| User | Role | What they can do |
| --- | --- | --- |
| `administrator` | `administrator` | Read and add tasks, delete every task |
| `editor` | `editor` | Read and add tasks, delete its own |
| `viewer` | `viewer` | Read the tasks |

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build an app

```bash
cd ~/workspace/dev
bash cmd-meteor-project.sh meteorsite --install --add-users                              # the current release, 3.6.4
bash cmd-meteor-project.sh meteorsite --meteor-version 3.6.4 --install --add-users       # a release of the framework
bash cmd-meteor-project.sh meteorbare                                                    # the skeleton as it comes, not built
```

| Flag | What it does |
| --- | --- |
| `--install` | The test app of the step pack: the standard login buttons, roles, a shared task list with its server methods, the mail of the accounts, one server method that fails on purpose; built for production and served. Without it the skeleton as it comes, not built yet |
| `--add-users` | With `--install`: the accounts administrator, editor and viewer |
| `--meteor-version <X.Y.Z>` | The release of the framework's tool, `3.6.4` (the current one) by default |
| `--launch` | Open the app when it is ready |

The app answers at `https://meteorsite.ddev.site`, its mail at `https://meteorsite.ddev.site:8026`. A project of the
same name is deleted first. A build takes about five minutes the first time (the tool's download, then the
production build).

### Work on an app

```bash
bash cmd-tools-meteor-cli.sh meteorsite                                # release, address, build, what it holds
bash cmd-tools-meteor-cli.sh meteorsite --meteor list                  # the framework's tool in the app folder of the web container
bash cmd-tools-meteor-cli.sh meteorsite --npm "ls jquery"              # its npm
bash cmd-tools-meteor-cli.sh meteorsite --build                        # a new production build, served
bash cmd-tools-meteor-cli.sh meteorsite --restart                      # the database and the app started again
bash cmd-tools-meteor-cli.sh meteorsite --logs                         # the end of the web container's log
bash cmd-tools-meteor-cli.sh meteorsite --counts                       # the accounts and the tasks the test app holds
bash cmd-tools-meteor-cli.sh meteorsite --add-users                    # the default accounts again
bash cmd-tools-meteor-cli.sh meteorsite --cancel-users                 # remove them
```

A value of `--meteor` that starts with a dash is joined to the flag with `=`, or the tool takes it for an option of
its own.

### The default accounts

| Account | Address | Role | Handle in the tests |
| --- | --- | --- | --- |
| `administrator` | `administrator@example.com` | administrator: add, delete every task | `administrator` |
| `editor` | `editor@example.com` | editor: add, delete its own | `editor` |
| `viewer` | `viewer@example.com` | viewer: read | `viewer` |

Each account has the password of the workspace's other default lists and signs in with its user name or its address.
They are written to a file only its owner reads, which the server of the test app applies when it starts and deletes
(never on a command line). **Cancel** removes them. They are for local apps and for tests.

The row's Tests menu offers **Add the test users** and **Cancel the test users** for an app this plugin claims: they
run the same list as

```bash
bash cmd-tools-add-users.sh meteorsite meteor       # the core's tool, with the plugin's list
bash cmd-tools-cancel-users.sh meteorsite meteor
```

An app built without `--install` has not the test app: the tools say so and change nothing.

### Test an app

```bash
bash cmd-tools-testing.sh meteorsite                  # webship-js, the step pack, the users registry, a first feature
bash cmd-tools-testing.sh meteorsite --run            # run the suite in the container
bash cmd-tools-testing.sh meteorsite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a Meteor app it also adds `@webship-js/meteor-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes the address of the mail
catcher (`mailUrl`, port 8026 of the app), the users registry (the handles above, overridable with
`CMS_<HANDLE>_USERNAME`, `_EMAIL` and `_PASSWORD`), the tags that keep the pack's assertions that must fail out of a
normal run, and the app's address in place of the starter's `http://localhost:8080`. It places
`tests/features/site.feature` when the project has none, and makes sure the default accounts are in an app with the
test app. Run it again and it adds what is missing and keeps what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `meteor-scenarios` lists them by
area):

```gherkin
Feature: The tasks
  Scenario: The server undoes a change it refuses
    Given I am a logged in user with the "viewer" user
    When I wait for the data of the page
    And the connection to the server is lost
    And I fill in "New task" with "Webship test refused"
    And I press "Add task"
    Then I should see "Webship test refused"
    When the connection to the server comes back
    Then I should not see "Webship test refused"
    And I should see "You may not change the tasks."
```

`tests/features/site.feature` and the features of the step pack pass on an app built with `--install --add-users`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `meteor-site-builder` | Build, maintain or remove an app with the commands above, in containers only |
| Agent | `meteor-tester` | Set the testing stack up, look at the app in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never creates an account in a suite and never writes a platform name into a step phrase |
| Skill | `meteor-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the handles of the users registry, the traps found on a real app, and three features that pass on an app with the test app and the default accounts |
| Command | `/meteor-test <site> [feature or @tag]` | Run the suite of an app from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `meteor-build-and-test` | Start a session that builds an app, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `meteor-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of an app |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh meteor-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh meteor-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh meteor-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from
the folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout
are Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says
in words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI
as it is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/meteor.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
