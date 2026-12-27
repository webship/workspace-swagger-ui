# Changelog

## 1.0.1 (2026-12-27)

- #3 Take the network lock and wait without a sleep loop: `ddev config`, `ddev start` and the delete before a build
  hold the machine's ddev lock (the one the dashboard and the core's ddev wrapper hold), and the wait for the demo
  is curl asking again; `wait` and `lock_wait` in `core/config/plugin.swagger-ui.settings.yml`.

## 1.0.0 (2026-12-20)

- First release: the API docs demo builder (`cmd-swagger-ui-project.sh`, the demo of `@webship-js/swagger-ui-steps`:
  the docs page of the swagger-ui-dist package for two small made-up APIs, in a generic DDEV project, with its
  accounts and `--dist <release>`), its check tool (`cmd-tools-swagger-ui.sh`: where the page is, the operations, the
  release and another one, the accounts), the four user functions the core calls (with the dashed names too,
  webship/workspace#1154), the testing hook that wires the step pack, the accounts and a first feature into the demo's
  tests, and the AI items: the agents `swagger-ui-site-builder` and `swagger-ui-tester`, the skill
  `swagger-ui-scenarios`, the command `/swagger-ui-test` and two prompts.
