import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { spawnSync } from 'child_process';

// Compiled, these tests run from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const FUNCTIONS = path.join(PKG, 'scripts', 'functions', 'fun-swagger-ui.sh');

// The cucumber.js webship-js scaffolds, as far as the testing hook reads it.
const SCAFFOLD = `module.exports = {
  default: {
    requireModule: ['tsx/cjs'],
    require: [
      'node_modules/webship-js/tests/step-definitions/**/*.js',          // Webship-js core step definitions.
      'tests/step-definitions/**/*.js',                                  // Your custom step definitions.
    ],
    paths: ['tests/features/**/*.feature'],
    worldParameters: {
      launchUrl: process.env.LAUNCH_URL || 'http://localhost:8080',
    },
  },
};
`;

/**
 * A project folder with the testing stack scaffolded, and the tooling folder the installer would have filled. An API
 * docs demo of this plugin has the builder's .ddev/config.swagger-ui.yaml; another project is a DDEV project of its
 * platform.
 */
function project(kind: 'demo' | 'drupal' | 'other-runtime') {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'swagger-ui-plugin-'));
  const dir = path.join(root, 'dev', 'site1');
  fs.mkdirSync(path.join(dir, '.ddev'), { recursive: true });
  if (kind === 'other-runtime') fs.rmSync(path.join(dir, '.ddev'), { recursive: true });
  else fs.writeFileSync(path.join(dir, '.ddev', 'config.yaml'), `name: site1\ntype: ${kind === 'drupal' ? 'drupal11' : 'generic'}\n`);
  if (kind === 'demo') fs.writeFileSync(path.join(dir, '.ddev', 'config.swagger-ui.yaml'), 'web_extra_daemons:\n  - name: api-docs\n');
  fs.writeFileSync(path.join(dir, 'cucumber.js'), SCAFFOLD);
  fs.writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ name: 'site1', devDependencies: { 'webship-js': '^2.0.21' } }, null, 2));
  const scripts = path.join(root, 'core', 'scripts');
  const plugin = path.join(scripts, 'plugins', 'swagger-ui');
  fs.mkdirSync(plugin, { recursive: true });
  fs.copyFileSync(path.join(PKG, 'testing/site.feature'), path.join(plugin, 'site.feature'));
  return { root, dir, scripts };
}

const LIBRARY = JSON.stringify({ openapi: '3.1.0', info: { title: 'Library API', version: '1.4.0' }, paths: { '/books': { get: { summary: 'List the books' }, post: { summary: 'Add a book', security: [{ ApiKeyAuth: [] }] } } } });

/** Run bash with the plugin's functions sourced and `ddev` replaced by a recorder of its command lines. */
function bash(script: string, env: Record<string, string> = {}) {
  const fake = [
    'ddev() {',
    '  echo "ddev $*" >> "${DDEV_LOG:-/dev/null}" ;',
    '  if [ ! -t 0 ] ; then cat > /dev/null ; fi ;',
    '  case "$*" in',
    '    *describe*) echo \'{"status":"running"}\' ;;',
    '    */health*) echo "ok swagger-ui-dist 5.36.0" ;;',
    `    */openapi/*.json*) echo '${LIBRARY}' ;;`,
    '  esac',
    '  return 0 ;',
    '}',
    'sleep() { : ; }',
  ].join('\n');
  return spawnSync('bash', ['-c', `${fake}\nsource ${FUNCTIONS}\n${script}`], { encoding: 'utf8', env: { ...process.env, ...env } });
}

test('the demo\'s accounts: administrator, editor and viewer, each with its role and a made-up key and token', () => {
  const r = bash('set_swagger_ui_users ; for u in "${users[@]}" ; do n="user_${u}_name" ; r="user_${u}_role" ; k="user_${u}_key" ; t="user_${u}_token" ; echo "${!n}|${!r}|${!k}|${!t}" ; done');
  assert.strictEqual(r.status, 0, r.stderr);
  const rows = r.stdout.trim().split('\n').map((l) => l.split('|'));
  assert.deepStrictEqual(rows.map((x) => x[0]), ['administrator', 'editor', 'viewer']);
  for (const [name, role, key, token] of rows) {
    assert.strictEqual(role, name);
    assert.strictEqual(key, `demo-key-${name}`);
    assert.strictEqual(token, `demo-token-${name}`);
  }
});

test('adding the accounts writes the demo\'s accounts file; cancelling empties it', () => {
  const p = project('demo');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' };
  const add = bash('set_swagger_ui_users ; add_swagger_ui_users', env);
  assert.strictEqual(add.status, 0, add.stderr + add.stdout);
  const file = path.join(p.dir, 'site', 'accounts.json');
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  assert.deepStrictEqual(Object.keys(data), ['administrator', 'editor', 'viewer']);
  assert.deepStrictEqual(data.editor, { password: 'dD.123123ddd', role: 'editor', apiKey: 'demo-key-editor', token: 'demo-token-editor' });
  assert.doesNotMatch(add.stdout, /dD\.123123ddd|demo-key|demo-token/, 'no password, key or token in the output');
  const cancel = bash('set_swagger_ui_users ; cancel_swagger_ui_users', env);
  assert.strictEqual(cancel.status, 0, cancel.stderr + cancel.stdout);
  assert.deepStrictEqual(JSON.parse(fs.readFileSync(file, 'utf8')), {});
});

test('a core that looks for the functions by the dashed name finds them (webship/workspace#1154)', () => {
  const p = project('demo');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' };
  // As fun-users.sh does it: declare -f <verb>_${distribution_name}_users (dashes kept for the cancel), then calls it.
  const r = bash('distribution_name=swagger-ui ; fn="${distribution_name//-/_}" ; for name in set_${fn}_users add_${fn}_users cancel_${fn}_users testing_configure_${fn} set_${distribution_name}_users add_${distribution_name}_users cancel_${distribution_name}_users testing_configure_${distribution_name} ; do declare -f "${name}" > /dev/null || { echo "no ${name}" ; exit 1 ; } ; done ; set_${distribution_name}_users ; add_${distribution_name}_users > /dev/null ; cancel_${distribution_name}_users', env);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  assert.match(r.stdout, /signs in no account now/);
  assert.doesNotMatch(r.stdout + r.stderr, /drush/);
});

test('the accounts tools refuse a project that is not an API docs demo, and change nothing', () => {
  const p = project('drupal');
  const r = bash('set_swagger_ui_users ; add_swagger_ui_users', { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' });
  assert.notStrictEqual(r.status, 0);
  assert.match(r.stdout, /is not an API docs demo of this plugin/);
  assert.ok(!fs.existsSync(path.join(p.dir, 'site')));
});

test('the check tool reads the demo from its web container: where it is, its operations, its release, another release', () => {
  const p = project('demo');
  fs.mkdirSync(path.join(p.dir, 'site'), { recursive: true });
  fs.writeFileSync(path.join(p.dir, 'site', 'accounts.json'), '{ "editor": { "role": "editor" } }');
  const log = path.join(p.root, 'ddev.log');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1', DDEV_LOG: log, ADD_USERS: '', CANCEL_USERS: '', DIST: '' };
  const fn = 'trim_project_name() { : ; } ;';
  const status = bash(`${fn} swagger_ui_tool`, env);
  assert.strictEqual(status.status, 0, status.stderr + status.stdout);
  assert.match(status.stdout, /the docs page:\s+https:\/\/site1\.ddev\.site \(swagger-ui-dist 5\.36\.0\)/);
  assert.match(status.stdout, /its accounts:\s+editor \(editor\)/);
  const ops = bash(`${fn} swagger_ui_tool`, { ...env, OPERATIONS: 'yes' });
  assert.match(ops.stdout, /Library API 1\.4\.0 \(OpenAPI 3\.1\.0\)/);
  assert.match(ops.stdout, /POST\s+\/books\s+Add a book\s+\[needs authorization\]/);
  const dist = bash(`${fn} swagger_ui_tool`, { ...env, DIST: '5.30.0' });
  assert.match(dist.stdout, /is now swagger-ui-dist 5\.36\.0/);
  const bad = bash(`${fn} swagger_ui_tool`, { ...env, DIST: '5.30; rm -rf /' });
  assert.notStrictEqual(bad.status, 0);
  assert.match(bad.stdout, /is not one/);
  const recorded = fs.readFileSync(log, 'utf8');
  assert.match(recorded, /ddev exec curl -fsS 'http:\/\/127\.0\.0\.1:8080\/openapi\/library\.json'/);
  assert.match(recorded, /npm install --no-save --no-audit --no-fund 'swagger-ui-dist@5\.30\.0'/);
  assert.doesNotMatch(recorded, /rm -rf/);
});

test('the check tool refuses a project that is not an API docs demo', () => {
  const p = project('drupal');
  const r = bash('trim_project_name() { : ; } ; swagger_ui_tool', { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' });
  assert.notStrictEqual(r.status, 0);
  assert.match(r.stdout, /is not an API docs demo of this plugin/);
});

test('the builder refuses a bad name and --add-users without --install, before it changes anything', () => {
  const p = project('demo');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', DDEV_LOG: path.join(p.root, 'ddev.log') };
  const fn = 'trim_project_name() { : ; } ; drop_database() { echo dropped ; } ; ddev_nodejs_version() { echo 24 ; } ; ddev_up() { : ; } ;';
  const users = bash(`${fn} swagger_ui_build`, { ...env, PROJECT_NAME: 'site2', ADD_USERS: 'yes', INSTALL: '' });
  assert.notStrictEqual(users.status, 0);
  assert.match(users.stdout, /--add-users needs --install/);
  const name = bash(`${fn} swagger_ui_build`, { ...env, PROJECT_NAME: 'My_Site' });
  assert.notStrictEqual(name.status, 0);
  assert.match(name.stdout, /must be small letters, digits and dashes/);
  for (const r of [users, name]) assert.doesNotMatch(r.stdout, /dropped/, 'nothing was dropped');
});

test('the builder writes the claim, the memory cap and the demo from a pack tarball or folder', () => {
  const p = project('demo');
  const src = fs.mkdtempSync(path.join(os.tmpdir(), 'swagger-ui-pack-'));
  fs.mkdirSync(path.join(src, 'site', 'openapi'), { recursive: true });
  fs.writeFileSync(path.join(src, 'site', 'server.js'), '// demo\n');
  fs.writeFileSync(path.join(src, 'site', 'package.json'), '{}\n');
  fs.writeFileSync(path.join(src, 'site', 'openapi', 'library.json'), LIBRARY);
  const r = bash(`swagger_ui_write_ddev_config "${p.dir}" site1.ddev.site && SWAGGER_UI_STEPS_SOURCE="${src}" swagger_ui_fetch_demo "${p.dir}"`);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  const claim = fs.readFileSync(path.join(p.dir, '.ddev', 'config.swagger-ui.yaml'), 'utf8');
  assert.match(claim, /  - SCARF_ANALYTICS=false/, 'the docs page installs without its install-time analytics');
  assert.match(fs.readFileSync(path.join(p.dir, '.ddev', 'docker-compose.swagger-ui-memory.yaml'), 'utf8'), /mem_limit: 512m/);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'site', 'server.js'), 'utf8'), '// demo\n');
  assert.ok(fs.existsSync(path.join(p.dir, 'site', 'openapi', 'library.json')));
});

test('the testing hook gives a demo the pack, its accounts, the tags, its address and a first feature, once', () => {
  const p = project('demo');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' };
  const r = bash(`testing_configure_swagger_ui "${p.dir}"`, env);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  const pkg = JSON.parse(fs.readFileSync(path.join(p.dir, 'package.json'), 'utf8'));
  assert.strictEqual(pkg.devDependencies['@webship-js/swagger-ui-steps'], '^2.0.0');
  const cucumber = fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8');
  assert.match(cucumber, /'node_modules\/webship-js\/tests\/step-definitions\/\*\*\/\*\.js',.*\n\s+'node_modules\/@webship-js\/swagger-ui-steps\/tests\/step-definitions\/\*\*\/\*\.js',/, 'the pack after webship-js');
  assert.match(cucumber, /tags: process\.env\.CUCUMBER_TAGS \|\| 'not @wip and not @must-fail',/);
  assert.match(cucumber, /apiDocs: \{ path: process\.env\.API_DOCS_PATH \|\| '\/', wait: 20 \},/);
  assert.match(cucumber, /editor: \{ username: 'editor', password: process\.env\.API_PASSWORD \|\| 'dD\.123123ddd', apiKey: 'demo-key-editor', token: 'demo-token-editor' \},/);
  assert.match(cucumber, /process\.env\.LAUNCH_URL \|\| 'https:\/\/site1\.ddev\.site'/);
  assert.match(fs.readFileSync(path.join(p.dir, 'tests', 'features', 'api-docs.feature'), 'utf8'), /When I authorize "ApiKeyAuth" as "editor"/);
  const again = bash(`testing_configure_swagger_ui "${p.dir}"`, env);
  assert.strictEqual(again.status, 0, again.stderr);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), cucumber, 'the second run changes nothing in cucumber.js');
});

test('the testing hook leaves a project it did not build alone', () => {
  for (const kind of ['drupal', 'other-runtime'] as const) {
    const p = project(kind);
    const r = bash(`testing_configure_swagger_ui "${p.dir}"`, { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' });
    assert.strictEqual(r.status, 0, r.stderr);
    assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), SCAFFOLD);
    assert.strictEqual(r.stdout, '');
  }
});
