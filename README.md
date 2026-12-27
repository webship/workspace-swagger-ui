# @webship.co/workspace-swagger-ui

<p align="center"><img src="https://raw.githubusercontent.com/webship/swagger-ui-steps/2.0.x/assets/logo.svg" alt="Swagger logo" width="96"></p>

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-swagger-ui) · [GitHub](https://github.com/webship/workspace-swagger-ui) · [Issues](https://github.com/webship/workspace-swagger-ui/issues) · [Releases](https://github.com/webship/workspace-swagger-ui/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

The API docs page for the [Webship Workspace](https://github.com/webship/workspace) dashboard. Most OpenAPI services
serve their docs with [Swagger UI](https://github.com/swagger-api/swagger-ui): the operations by tag, Try it out,
Authorize, the schemas. This plugin brings that page into the workspace:

- a builder for an **API docs demo** project: the docs page of the `swagger-ui-dist` package (from npm) for two small
  APIs it answers itself, with made-up data that a request never changes, and its accounts;
- a tool that says where a demo's page is, lists the operations of its APIs, and serves another release of the page;
- the [API docs step pack](https://github.com/webship/swagger-ui-steps) wired into the demo's testing setup, with its
  accounts and a first feature;
- its AI items (two agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): a demo is a row like any other, so the row menus the core draws
(start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its demos with a file of its own
(`.ddev/config.swagger-ui.yaml`), so the Tests menu of the row offers the plugin's test users (see
[The demo's accounts](#the-demos-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its demo the way the
workspace's Node.js plugins do: a generic project whose web container runs the app as a daemon.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-swagger-ui --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate swagger-ui --with-needs                        # plugins.swagger-ui in settings.yml
bash core/scripts/plugins.sh --install swagger-ui                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure swagger-ui                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require swagger-ui --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove swagger-ui` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-swagger-ui-project.sh`, `cmd-tools-swagger-ui.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `swagger-ui-site-builder`, `swagger-ui-tester` | `ai-agents/` |
| The skill `swagger-ui-scenarios` | `ai-skills/` |
| The command `/swagger-ui-test` | `ai-commands/` |
| The prompts `swagger-ui-build-and-test`, `swagger-ui-api-recipes` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate swagger-ui --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install swagger-ui
```

Everything runs in containers, through the container tool the workspace already needs: the demo is Node.js in the
project's web container, npm fetches it from the step pack's package and installs the docs page there (its
install-time analytics off), and the tool asks the demo with curl in the same container. The plugin asks for no command
of its own on the machine (python3 formats the tool's answers, as for the core's own tools). Its projects run on DDEV,
the workspace's default runtime; the builder and the tool do not serve the other runtimes of the workspace yet.

A demo is light: one web container capped at 512 MB, no database, about 120 MB of memory in use, on the image the
workspace's generic projects share, and about 15 MB of the docs page.

**The plugin's name has a dash.** The core's tools look for its functions with the dash turned into an underscore
(`set_swagger_ui_users`), and the cancel with the dash kept (`cancel_swagger-ui_users`, webship/workspace#1154): the
plugin defines both names.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-swagger-ui-project.sh` | The builder, in the Build list as **API docs page (an API docs demo, with its accounts)**, installed into every sites folder |
| `commands/cmd-tools-swagger-ui.sh` | A demo of the folder: where its page is, the operations of its APIs, the release of the page and another release, its accounts |
| `scripts/functions/fun-swagger-ui.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_swagger_ui_users`, `add_swagger_ui_users`, `cancel_swagger_ui_users`, `testing_configure_swagger_ui`, and the same with the dash) |
| `scripts/args/arg-swagger-ui.sh`, `arg-swagger-ui-tool.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature a demo gets when testing is set up (`tests/features/api-docs.feature`) |
| `ai/agents/swagger-ui-site-builder.md` | The agent that builds and checks demos with these commands |
| `ai/agents/swagger-ui-tester.md` | The agent that writes and runs API docs scenarios with the step pack |
| `ai/skills/swagger-ui-scenarios/` | The skill: the step pack's phrases by area, the traps found on the real page, three example features |
| `ai/commands/swagger-ui-test.md` | The slash command `/swagger-ui-test <site>`: set up, match every step, run, report |
| `ai/prompts/swagger-ui-build-and-test.md`, `swagger-ui-api-recipes.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about the API docs page here |
| `features/swagger-ui.feature` | Scenarios for the dashboard's own browser suite |

The demo itself (`site/server.js`, `site/package.json` and `site/openapi/` of `@webship-js/swagger-ui-steps`) is not
copied here: the builder takes it from the step pack's package at the release line it pins (`^2.0.0`), so the demo the
workspace builds is the one the pack's CI proves. `SWAGGER_UI_STEPS_SOURCE=<a package tarball or a checkout of the
pack>` takes it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from the reference

| | WordPress (the reference) | The API docs page |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=generic --webserver-type=generic`, no database, Node.js 24: the demo is the web server |
| Recognised by | The DDEV project type | The file `.ddev/config.swagger-ui.yaml`: the demo as a daemon of the web container, its port, its settings, and the plugin's claim on the project |
| Getting the code | `wp core download` | The demo of the step pack (`npm pack @webship-js/swagger-ui-steps`), unpacked in the web container; the docs page from npm (`swagger-ui-dist`) |
| Accounts | WP-CLI | The demo's accounts file (`site/accounts.json`, read on every request) |
| Testing hook | Only its own sites | The same: only its own demos |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core offers the plugin's test users (`swagger-ui`) |

No public domain and no account anywhere. Swagger UI is under the Apache-2.0 licence.

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build an API docs demo

```bash
cd ~/workspace/dev
bash cmd-swagger-ui-project.sh swaggeruisite --install --add-users              # the demo and its accounts
bash cmd-swagger-ui-project.sh swaggeruisite --install --add-users --dist 5.36.0
bash cmd-swagger-ui-project.sh swaggeruibare                                    # the project only
```

| Flag | What it does |
| --- | --- |
| `--install` | The API docs demo of the step pack. Without it the project only |
| `--add-users` | With `--install`: the accounts administrator, editor and viewer |
| `--dist` | With `--install`: serve this release of the docs page (`5.36.0`, or `latest`) |
| `--launch` | Open the page when it is ready |

The page answers at `https://swaggeruisite.ddev.site` (the address box of the top bar at `/explore`). A project of the
same name is deleted first. A build takes about a minute.

`ddev config`, `ddev start` and `ddev restart` run one at a time on the machine: the builder and its tool hold the
lock the dashboard and the core's ddev wrapper hold (`.ddev-router.lock` in the workspace folder; `WORKSPACE_DDEV_LOCK`
names another file), so two builds never recreate DDEV's router at once. The builder waits for the demo by asking it
again, not by sleeping. Two optional keys in `core/config/plugin.swagger-ui.settings.yml` set how long: `wait` (the
seconds it waits for the demo to answer, 120 by default) and `lock_wait` (the seconds it waits for the lock, 1800).

| API | What it has |
| --- | --- |
| Library API (OpenAPI 3.1), `/openapi/library.json` | Books and authors under `/api/v1` and `/api/v2` (two servers); an API key (`X-API-Key`), a bearer token, basic auth; writes for editors and administrators, deletes for administrators; a deprecated operation |
| Notes API (OpenAPI 3.0), `/openapi/notes.json` | Notes under `/notes-api/{version}` (a server variable); a list parameter, a form body, a file upload |

### Check a demo

```bash
bash cmd-tools-swagger-ui.sh mysite                     # where its page is, the release it serves, its accounts
bash cmd-tools-swagger-ui.sh mysite --operations        # the operations of its APIs, and which need authorization
bash cmd-tools-swagger-ui.sh mysite --info              # the release of the docs page
bash cmd-tools-swagger-ui.sh mysite --dist latest       # serve another release (a release number, or latest)
```

`mysite` is an API docs demo of the folder. The requests go from its web container to the demo (`http://127.0.0.1:8080`
there): no port of the host, no certificate.

### The demo's accounts

| Account | Role | API key | Token |
| --- | --- | --- | --- |
| `administrator` | administrator: reads, adds and removes books | `demo-key-administrator` | `demo-token-administrator` |
| `editor` | editor: reads and adds books | `demo-key-editor` | `demo-token-editor` |
| `viewer` | viewer: reads only | `demo-key-viewer` | `demo-token-viewer` |

Each has the workspace's shared password for basic auth. The keys and tokens are made up and work only on the demo.
**Cancel** empties the accounts file, and the API then signs in nobody.

```bash
bash cmd-tools-swagger-ui.sh swaggeruisite --add-users        # the accounts again
bash cmd-tools-swagger-ui.sh swaggeruisite --cancel-users     # take them away
bash cmd-tools-add-users.sh swaggeruisite swagger-ui          # the core's tools, with the plugin's list (the row's Tests menu)
bash cmd-tools-cancel-users.sh swaggeruisite swagger-ui
```

### Test the docs page

```bash
bash cmd-tools-testing.sh swaggeruisite                 # webship-js, the API docs step pack, the accounts, a first feature
bash cmd-tools-testing.sh swaggeruisite --run           # run the suite in the container
bash cmd-tools-testing.sh swaggeruisite --run --path tests/features/api-docs.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a demo of this plugin it also adds `@webship-js/swagger-ui-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, and writes the page's path
(`apiDocs: { path: '/' }`), the accounts in the users registry, the tags that keep the pack's assertions that must fail
out of a normal run, its address in place of the starter's `http://localhost:8080`, and
`tests/features/api-docs.feature`. Run it again and it adds what is missing and keeps what you changed. A project the
plugin did not build is left alone.

A scenario of your own reads like this one (the skill `swagger-ui-scenarios` lists the phrases by area):

```gherkin
Feature: Adding a book from the docs page
  Scenario: An editor's API key signs in, and Try it out adds a book
    Given I am on the API docs
    When I authorize "ApiKeyAuth" as "editor"
    And I try out the operation "POST /books"
    And I execute the operation
    Then the shown response code should be 201
    And the shown response value "createdBy" should be "editor"
```

`tests/features/api-docs.feature` and the features of the step pack pass on a demo built with `--install --add-users`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `swagger-ui-site-builder` | Build and check an API docs demo, switch the release of its page, in containers only |
| Agent | `swagger-ui-tester` | Set the testing stack up, look at the docs page in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never creates an account in a suite and never writes a platform name into a step phrase |
| Skill | `swagger-ui-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the traps found on the real page, and three features that pass on a demo |
| Command | `/swagger-ui-test <site> [feature or @tag]` | Run the suite of a site from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `swagger-ui-build-and-test` | Start a session that builds a demo, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `swagger-ui-api-recipes` | Start a session that writes and runs the scenarios of a part of the page, from what it really shows |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh swagger-ui-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh swagger-ui-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh swagger-ui-test --install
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

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/swagger-ui.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.

## Logo

The logo is the Swagger mark from [Simple Icons](https://simpleicons.org) 16.37.0 (CC0-1.0), filled with its brand
colour, shown from the step pack's repository. The Swagger name and logo belong to their owner; this plugin is not
affiliated with or endorsed by them.
