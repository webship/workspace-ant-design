<p align="center"><img src="https://raw.githubusercontent.com/webship/ant-design-steps/2.0.x/assets/logo.svg" alt="Ant Design logo" width="120"></p>

# @webship.co/workspace-ant-design

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-ant-design) · [GitHub](https://github.com/webship/workspace-ant-design) · [Issues](https://github.com/webship/workspace-ant-design/issues) · [Releases](https://github.com/webship/workspace-ant-design/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Ant Design for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a real
app of the Ant Design component set in containers (React with Vite and the component set at a pinned release, and the
test app of the step pack: an admin demo with a sign-up form, pickers, a table of users, windows, messages, tabs, menus
and uploads, built and served by the pack's small server), a tool that runs npm, the build and the log of an app, the
[Ant Design step pack](https://github.com/webship/ant-design-steps) wired into the workspace's testing setup, and its
AI items (two agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): an app is a row like any other, so the row menus the core draws
(start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its apps with a file of its own
(`.ddev/config.ant-design.yaml`), so the Tests menu of the row asks the plugin for its test users, and an app has
none (see [No accounts](#no-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its app the way the
workspace's other JavaScript plugins run theirs: a generic project whose web container serves the app as a daemon.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-ant-design --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate ant-design --with-needs                        # plugins.ant-design in settings.yml
bash core/scripts/plugins.sh --install ant-design                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure ant-design                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require ant-design --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove ant-design` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-ant-design-project.sh`, `cmd-tools-ant-design-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `ant-design-site-builder`, `ant-design-tester` | `ai-agents/` |
| The skill `ant-design-scenarios` | `ai-skills/` |
| The command `/ant-design-test` | `ai-commands/` |
| The prompts `ant-design-build-and-test`, `ant-design-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate ant-design --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install ant-design
```

Everything the builder runs for an app runs in containers, through the container tool the workspace already needs:
npm (which also fetches the test app from the step pack's package), the build and the app's server run in the web
container. The plugin asks for no command of its own on the machine. Its apps run on DDEV, the workspace's default
runtime; the builder does not offer the other runtimes of the workspace yet.

An app is one web container with Node.js 24, capped at 1 GB (the build needs about 300 MB; the server about 50 MB), and
no database container.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-ant-design-project.sh` | The builder, in the Build list as **Ant Design (an app of the component set, with the test app)**, installed into every sites folder |
| `commands/cmd-tools-ant-design-cli.sh` | The run of an app: what it is, npm in its folder, a new build, a restart, its log, the files it serves |
| `scripts/functions/fun-ant-design.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_ant_design_users`, `add_ant_design_users`, `cancel_ant_design_users`, `testing_configure_ant_design`, and the users functions under the dashed name too: see [No accounts](#no-accounts)) |
| `scripts/args/arg-ant-design.sh`, `arg-ant-design-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature an app gets when testing is set up |
| `ai/agents/ant-design-site-builder.md` | The agent that builds and maintains apps with these commands |
| `ai/agents/ant-design-tester.md` | The agent that writes and runs scenarios with the Ant Design step pack |
| `ai/skills/ant-design-scenarios/` | The skill: the step pack's phrases by area, the traps found on a real app, three example features |
| `ai/commands/ant-design-test.md` | The slash command `/ant-design-test <site>`: set up, match every step, run, report |
| `ai/prompts/ant-design-build-and-test.md`, `ant-design-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Ant Design here |
| `features/ant-design.feature` | Scenarios for the dashboard's own browser suite |

The test app itself (`site/` of `@webship-js/ant-design-steps`) is not copied here: the builder takes it from the step
pack's package at the release line it pins (`^2.0.0`), so the app the workspace builds is the one the pack's CI proves.
`ANT_DESIGN_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a CMS

An app of a component set ships no fixed content and has no accounts, and DDEV has no project type for it. The plugin
keeps the shape of the reference and changes only this:

| | WordPress (the reference) | Ant Design |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=generic --webserver-type=generic`, no database container |
| Recognised by | The DDEV project type | The file `.ddev/config.ant-design.yaml`: the app's server as a daemon of the web container, the router's port, the release, and the plugin's claim on the project |
| Getting the code | `wp core download` | The test app of the step pack (its pages with `--install`, else a first page of its own), the component set pinned to the release, `npm install` in the web container |
| Install | `wp core install` | `vite build`, served by the pack's `serve.mjs` (node:http only) |
| Database | MariaDB | None |
| Accounts | WP-CLI | None: the app has no accounts |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core asks the plugin's list (`ant-design`), which is empty |

No public domain and no account anywhere: the app answers at `https://<name>.ddev.site` through the container tool's
router. Ant Design is under the MIT licence.

## No accounts

The app has no accounts: nobody signs in. `set_ant_design_users` gives an empty list, so **Add the test users** and
**Cancel the test users** of the row's Tests menu (and `bash cmd-tools-add-users.sh antdesignsite ant-design`) say so
and change nothing. `--add-users` of the builder is accepted for the Build form and adds nothing.

The plugin's name has a dash. The core's add tool looks for `set_ant_design_users` and `add_ant_design_users`, while its
cancel tool looks for `cancel_ant-design_users` (webship/workspace#1154), so the three users functions answer under both
names.

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build an app

```bash
cd ~/workspace/dev
bash cmd-ant-design-project.sh antdesignsite --install                            # the test app, the current release (6.7.4)
bash cmd-ant-design-project.sh antdesignsite --antd-version 6.7.4 --install       # a release named
bash cmd-ant-design-project.sh antdesignbare                                      # a first page only: add yours in src/
```

| Flag | What it does |
| --- | --- |
| `--install` | The test app of the step pack: the pages Sign up, Pickers, Users, Windows, Feedback, Project tabs, Upload, Profile and Security, with a side menu and a top menu. Without it the same frame with a first page of its own |
| `--antd-version <X.Y.Z>` | The release of the component set, `6.7.4` (the current one) by default |
| `--add-users` | Accepted, and adds nothing: the app has no accounts |
| `--launch` | Open the app when it is ready |

The app answers at `https://antdesignsite.ddev.site`. A project of the same name is deleted first. A build takes about
a minute (npm, then the build).

### Work on an app

```bash
bash cmd-tools-ant-design-cli.sh antdesignsite                          # release, address, when it was built
bash cmd-tools-ant-design-cli.sh antdesignsite --npm "ls antd"          # npm in the app folder of the web container
bash cmd-tools-ant-design-cli.sh antdesignsite --build                  # a new build, served
bash cmd-tools-ant-design-cli.sh antdesignsite --restart                # the app's server started again
bash cmd-tools-ant-design-cli.sh antdesignsite --logs                   # the end of the web container's log
bash cmd-tools-ant-design-cli.sh antdesignsite --files                  # the files the build serves, to compare runs
```

A value of `--npm` that starts with a dash is joined to the flag with `=`, or the tool takes it for an option of its
own.

### Test an app

```bash
bash cmd-tools-testing.sh antdesignsite                  # webship-js, the step pack, the address, a first feature
bash cmd-tools-testing.sh antdesignsite --run            # run the suite in the container
bash cmd-tools-testing.sh antdesignsite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For an app of this plugin it also adds `@webship-js/ant-design-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes an empty users registry, the
tags that keep the pack's assertions that must fail out of a normal run, and the app's address in place of the
starter's `http://localhost:8080`. It places `tests/features/site.feature` when the project has none. Run it again and it
adds what is missing and keeps what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `ant-design-scenarios` lists them
by area):

```gherkin
Feature: The users table
  Scenario: Sort, then filter
    Given I am on "/#/users"
    When I sort the "Team members" table by "Age"
    Then the "Team members" table should be sorted by "Age" in ascending order
    When I filter the "City" column of the "Team members" table by "London"
    Then every row of the "Team members" table should have "London" in the "City" column
```

`tests/features/site.feature` and the features of the step pack pass on an app built with `--install`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `ant-design-site-builder` | Build, maintain or remove an app with the commands above, in containers only |
| Agent | `ant-design-tester` | Set the testing stack up, look at the app in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never writes a platform name into a step phrase |
| Skill | `ant-design-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the traps found on a real app, and three features that pass on an app with the test app |
| Command | `/ant-design-test <site> [feature or @tag]` | Run the suite of an app from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `ant-design-build-and-test` | Start a session that builds an app, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `ant-design-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of an app |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh ant-design-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh ant-design-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh ant-design-test --install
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

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/ant-design.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
