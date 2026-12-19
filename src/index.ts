/**
 * The API docs page for Webship Workspace: a plugin for the docs page most OpenAPI services serve (Swagger UI).
 *
 * What the package carries is placed by the installer from the manifest: the API docs demo builder and its check tool
 * in the sites folders, their functions and argparse under core/scripts/plugins/swagger-ui/ (with the first feature of
 * a demo), and its AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI
 * Skills, the command in AI Commands, the prompts in AI Prompts. Its testing hook adds the API docs step pack, the
 * demo's accounts and a first feature to the testing setup of a demo it built. The dashboard needs nothing drawn for
 * it: the builder is in the Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are
 * listed like any other. What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. An API docs demo is a generic DDEV project: the plugin claims it with
 * .ddev/config.swagger-ui.yaml, and the core's tools call its functions under swagger-ui (swagger_ui with underscores).
 */
export const PLATFORM = 'swagger-ui';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-swagger-ui-project.sh', 'cmd-tools-swagger-ui.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['swagger-ui-site-builder', 'swagger-ui-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['swagger-ui-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['swagger-ui-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['swagger-ui-build-and-test', 'swagger-ui-api-recipes'];

/** What the assistant is told about the API docs page in this workspace. */
export function assistantContext(): string {
  return [
    'The API docs page (a plugin, @webship.co/workspace-swagger-ui): the docs page most OpenAPI services serve (Swagger UI).',
    'An API docs demo is built with `bash cmd-swagger-ui-project.sh <name> --install --add-users` from a sites folder (dev, test, sandboxes, demos):',
    'a generic project with no database (512 MB) that serves the docs page of the swagger-ui-dist package (from npm) for two small made-up APIs it answers itself,',
    'the Library API (OpenAPI 3.1: books, authors, an API key, a bearer token, basic auth) and the Notes API (OpenAPI 3.0: a server variable, a form, a file upload), at https://<name>.ddev.site, the address box at /explore;',
    '`--add-users` gives the API the accounts administrator, editor and viewer (the workspace\'s password, API keys demo-key-<name> and tokens demo-token-<name>, all made up); `--dist <release>` serves another release of the page.',
    '`bash cmd-tools-swagger-ui.sh <name>` says where the page is; `--operations` lists the operations, `--info` the release, `--dist <release>` switches it, `--add-users` / `--cancel-users` the accounts.',
    '`bash cmd-tools-testing.sh <name>` adds the API docs step pack @webship-js/swagger-ui-steps, the accounts and a first feature to the demo\'s tests; `--run` runs the suite.',
    `For API docs work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Made-up data and keys only: never a real API key, token or account anywhere.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
