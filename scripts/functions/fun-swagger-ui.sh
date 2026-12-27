#!/usr/bin/env bash

# The API docs page of the Webship Workspace's projects (Swagger UI, the docs page most OpenAPI services serve): build
# an API docs demo project (the docs page of the swagger-ui-dist package for two small made-up APIs, with their
# accounts), check what a demo serves and switch its docs page to another release, and wire the API docs step pack
# into its testing setup.
#
# Placed by `plugins.sh --install swagger-ui` in core/scripts/plugins/swagger-ui/functions/, where bootstrap sources it
# after the core's own functions. Everything runs in containers (DDEV by default: npm and node run in the project's web
# container), never on the host. Only the open-source docs page and data of our own: no account anywhere.
#
# An API docs demo is a generic DDEV project that the plugin claims with a file of its own (.ddev/config.swagger-ui.yaml,
# written by the builder: the demo's daemon, its port and its settings). The core's tools look for these names, with the
# dashes of the plugin's name turned into underscores, and (webship/workspace#1154) for the cancel with the dashes
# kept; both are defined:
#   set_swagger_ui_users          the demo's accounts           (cmd-tools-add-users.sh <project> swagger-ui)
#   add_swagger_ui_users          write them to its accounts file (the same tool, and --add-users of the builder)
#   cancel_swagger_ui_users       empty the accounts file again (cmd-tools-cancel-users.sh <project> swagger-ui)
#   testing_configure_swagger_ui  the step pack in the testing stack (cmd-tools-testing.sh <project>)

# The step pack, and the release line it is required at. The demo the builder serves ships in that package (site/): the
# builder takes it from the release line below, or from the package tarball or folder SWAGGER_UI_STEPS_SOURCE names.
readonly SWAGGER_UI_STEPS_PACKAGE='@webship-js/swagger-ui-steps';
readonly SWAGGER_UI_STEPS_VERSION='^2.0.0';

# Where the demo lives in the web container.
readonly SWAGGER_UI_ROOT='/var/www/html';

# The demo's accounts: role-named, with the workspace's shared password, and a made-up API key and token each. A suite
# reads them as handles of the users registry (`I authorize "ApiKeyAuth" as "editor"`). Accounts are configuration: a
# suite never makes one.
function set_swagger_ui_users() {
  users=(administrator editor viewer);
  local user ;
  for user in "${users[@]}" ; do
    printf -v "user_${user}_name" '%s' "${user}" ;
    printf -v "user_${user}_mail" '%s' "${user}@example.com" ;
    printf -v "user_${user}_password" '%s' 'dD.123123ddd' ;
    printf -v "user_${user}_role" '%s' "${user}" ;
    printf -v "user_${user}_key" '%s' "demo-key-${user}" ;
    printf -v "user_${user}_token" '%s' "demo-token-${user}" ;
  done
}
function set_swagger-ui_users() { set_swagger_ui_users "$@" ; }

# Is this folder an API docs demo of this plugin? The builder leaves .ddev/config.swagger-ui.yaml in it.
function swagger_ui_is_project() {
  [ -f "$1/.ddev/config.swagger-ui.yaml" ] ;
}

# The folder of the project a tool was asked about, or say why not.
function swagger_ui_project_path() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." >&2 ;
    return 1 ;
  fi
  if [ ! -f "${project_path}/.ddev/config.yaml" ] ; then
    echo "${doc_name}/${PROJECT_NAME} is not a DDEV project." >&2 ;
    return 1 ;
  fi
  printf '%s' "${project_path}" ;
}

# Go to an API docs demo project, or say why not.
function swagger_ui_enter_demo() {
  local project_path ;
  project_path="$(swagger_ui_project_path)" || return 1 ;
  if ! swagger_ui_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not an API docs demo of this plugin (it has no .ddev/config.swagger-ui.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# The project's name as DDEV knows it (its address is https://<name>.ddev.site).
function swagger_ui_site_name() {
  local name ;
  name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "$1/.ddev/config.yaml" | head -n 1)" ;
  printf '%s' "${name:-${PROJECT_NAME}}" ;
}

# The plugin's claim on the project, and what DDEV runs for it: the demo as a daemon of the web container on port 8080
# (it installs the docs page from npm the first time, its install-time analytics off), the router's ports 80 and 443
# sent to it. Also the memory cap of the web container.
function swagger_ui_write_ddev_config() {
  local project_path="$1" host="$2" ;
  cat > "${project_path}/.ddev/config.swagger-ui.yaml" <<YAMLEOF
# The claim of the workspace's API docs plugin on this project (the docs page of two small made-up APIs at
# https://${host}). Written by the builder of the workspace; build again rather than editing by hand.
web_extra_exposed_ports:
  - name: api-docs
    container_port: 8080
    http_port: 80
    https_port: 443
web_extra_daemons:
  - name: api-docs
    command: "bash -c 'cd ${SWAGGER_UI_ROOT}/site && (test -d node_modules/swagger-ui-dist || npm install --omit=dev --no-audit --no-fund) && exec node server.js'"
    directory: ${SWAGGER_UI_ROOT}/site
web_environment:
  - PORT=8080
  - SCARF_ANALYTICS=false
  - ACCOUNTS_FILE=${SWAGGER_UI_ROOT}/site/accounts.json
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.swagger-ui-memory.yaml" <<YAMLEOF
# The memory cap of the web container of this API docs demo (written by the builder of the workspace).
services:
  web:
    mem_limit: 512m
YAMLEOF
}

# The demo of the step pack (site/server.js, site/package.json, site/openapi/) into the project's site/ folder: from the
# tarball or folder SWAGGER_UI_STEPS_SOURCE names, else from npm at the release line of this plugin (npm runs in the web
# container).
function swagger_ui_fetch_demo() {
  local project_path="$1" ;
  mkdir -p "${project_path}/site" ;
  if [ -n "${SWAGGER_UI_STEPS_SOURCE:-}" ] && [ -d "${SWAGGER_UI_STEPS_SOURCE}/site" ] ; then
    cp -r "${SWAGGER_UI_STEPS_SOURCE}/site/server.js" "${SWAGGER_UI_STEPS_SOURCE}/site/package.json" "${SWAGGER_UI_STEPS_SOURCE}/site/openapi" "${project_path}/site/" || return 1 ;
  elif [ -n "${SWAGGER_UI_STEPS_SOURCE:-}" ] && [ -f "${SWAGGER_UI_STEPS_SOURCE}" ] ; then
    tar -xzf "${SWAGGER_UI_STEPS_SOURCE}" -C "${project_path}/site" --strip-components=2 package/site/server.js package/site/package.json package/site/openapi || return 1 ;
  else
    ddev exec "cd /tmp && rm -rf webship-js-swagger-ui-steps-*.tgz && npm pack --silent '${SWAGGER_UI_STEPS_PACKAGE}@${SWAGGER_UI_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-swagger-ui-steps-*.tgz -C ${SWAGGER_UI_ROOT}/site --strip-components=2 package/site/server.js package/site/package.json package/site/openapi && rm -f webship-js-swagger-ui-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -s "${project_path}/site/server.js" ] && [ -s "${project_path}/site/openapi/library.json" ] \
    || { echo "The API docs demo of ${SWAGGER_UI_STEPS_PACKAGE} was not found." ; return 1 ; } ;
}

# The demo's accounts file: the accounts of set_swagger_ui_users, or none (then the API refuses every sign-in).
function swagger_ui_write_accounts() {
  local project_path="$1" which="${2:-all}" ;
  local user v_pass v_role v_key v_token first=1 ;
  mkdir -p "${project_path}/site" ;
  {
    echo '{' ;
    if [ "${which}" = 'all' ] ; then
      for user in "${users[@]}" ; do
        v_pass="user_${user}_password"; v_role="user_${user}_role"; v_key="user_${user}_key"; v_token="user_${user}_token";
        [ ${first} -eq 1 ] || echo ',' ;
        printf '  "%s": { "password": "%s", "role": "%s", "apiKey": "%s", "token": "%s" }' \
          "${user}" "${!v_pass}" "${!v_role:-viewer}" "${!v_key}" "${!v_token}" ;
        first=0 ;
      done
      echo ;
    fi
    echo '}' ;
  } > "${project_path}/site/accounts.json" ;
}

# A request to the demo from its web container (no port of the host, no certificate): the answer's body on the
# output. Run in the project folder.
function swagger_ui_get() {
  ddev exec "curl -fsS 'http://127.0.0.1:8080$1'" < /dev/null ;
}

# Wait until the demo answers (the first start installs the docs page from npm): curl asks again every two seconds
# until it answers, for up to plugin_swagger_ui_wait seconds (core/config/plugin.swagger-ui.settings.yml, 120 by
# default). Run in the project folder.
function swagger_ui_wait() {
  local limit="${plugin_swagger_ui_wait:-120}" ;
  [[ "${limit}" =~ ^[1-9][0-9]*$ ]] || limit=120 ;
  ddev exec "curl -fsS -o /dev/null --retry ${limit} --retry-delay 2 --retry-all-errors --retry-max-time ${limit} --max-time 10 'http://127.0.0.1:8080/health'" < /dev/null > /dev/null 2>&1 && return 0 ;
  echo "The API docs demo did not answer within ${limit} s: ddev logs -s web shows why." ;
  return 1 ;
}

# Build an API docs demo project from nothing: a generic DDEV project with no database; with --install the demo of the
# step pack served as a daemon; with --add-users the accounts its API signs in.
function swagger_ui_build() {
  trim_project_name ;
  local host="${PROJECT_NAME}.ddev.site" ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  if [ "${ADD_USERS}" == 'yes' ] && [ "${INSTALL}" != 'yes' ] ; then
    echo "--add-users needs --install: the accounts belong to the API docs demo." ;
    exit 1 ;
  fi
  if [ ${#PROJECT_NAME} -gt 40 ] || ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]] ; then
    echo "The project name ${PROJECT_NAME} must be small letters, digits and dashes (its address and its containers take it). Nothing was changed." ;
    exit 1 ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  # A project of the same name goes first, with its containers and volumes.
  swagger_ui_ddev_locked drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}/site" ;
  cd "${project_path}" || exit 1 ;

  # A generic project: the web container runs no web server of its own; the router sends the project's address to the
  # demo.
  swagger_ui_ddev_locked ddev config --project-type=generic --webserver-type=generic --docroot="" --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  swagger_ui_write_ddev_config "${project_path}" "${host}" || exit 1 ;
  set_swagger_ui_users ;
  swagger_ui_write_accounts "${project_path}" none ;
  swagger_ui_ddev_locked ddev_up start -y < /dev/null || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    echo "The API docs demo of ${SWAGGER_UI_STEPS_PACKAGE}." ;
    swagger_ui_fetch_demo "${project_path}" || { echo "The API docs demo could not be fetched from ${SWAGGER_UI_STEPS_PACKAGE}." ; exit 1 ; } ;
    if [ "${ADD_USERS}" == 'yes' ] ; then
      swagger_ui_write_accounts "${project_path}" all ;
    fi
    if [ -n "${DIST}" ] ; then
      swagger_ui_set_dist "${DIST}" || exit 1 ;
    fi
    # The daemon started before the demo was there: start it again (it installs the docs page), then wait for it.
    ddev exec "supervisorctl restart webextradaemons:api-docs > /dev/null 2>&1 || true" < /dev/null ;
    swagger_ui_wait || exit 1 ;
  fi

  echo "${doc_name} ${PROJECT_NAME} has been built." ;
  if [ "${INSTALL}" == 'yes' ] ; then
    echo "The API docs page: https://${host} ($(swagger_ui_versions)); the Library API and the Notes API, /explore for the address box." ;
    if [ "${ADD_USERS}" == 'yes' ] ; then
      echo "Its accounts: administrator, editor, viewer (the workspace's password; API keys demo-key-<name>, tokens demo-token-<name>, all made up)." ;
    else
      echo "No accounts: add them with cmd-tools-swagger-ui.sh ${PROJECT_NAME} --add-users." ;
    fi
  else
    echo "The project only (built without --install): no demo." ;
  fi
  users=() ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The release of the docs page the demo serves (run in the project folder).
function swagger_ui_versions() {
  local health ;
  health="$(swagger_ui_get /health 2>/dev/null)" ;
  if [ -n "${health}" ] ; then
    echo "${health#ok }" | tr -d '\n' ;
  else
    echo "the demo is not answering" ;
  fi
}

# Install another release of the docs page in the demo (swagger-ui-dist@<release>), then start the demo again. Run in
# the project folder.
function swagger_ui_set_dist() {
  local release="$1" ;
  if ! [[ "${release}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$|^latest$ ]] ; then
    echo "The release ${release} is not one: give it as 5.36.0, or latest." ;
    return 1 ;
  fi
  ddev exec "cd ${SWAGGER_UI_ROOT}/site && SCARF_ANALYTICS=false npm install --no-save --no-audit --no-fund 'swagger-ui-dist@${release}' > /dev/null" < /dev/null || return 1 ;
  ddev exec "supervisorctl restart webextradaemons:api-docs > /dev/null 2>&1 || true" < /dev/null ;
  swagger_ui_wait || return 1 ;
  echo "The docs page of ${PROJECT_NAME} is now $(swagger_ui_versions)." ;
}

# Write the accounts to the demo's accounts file (the demo reads it on every request: nothing to restart).
function add_swagger_ui_users() {
  swagger_ui_enter_demo || return 1 ;
  local user ;
  for user in "${users[@]}" ; do
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${user}";
    echo " ================================================================= ";
  done
  swagger_ui_write_accounts "$(pwd)" all ;
  echo "The API of ${PROJECT_NAME} signs in ${users[*]}." ;
  cd ${WORKSPACE_ROOT}/${doc_name};
}
function add_swagger-ui_users() { add_swagger_ui_users "$@" ; }

# Empty the demo's accounts file: its API then refuses every sign-in.
function cancel_swagger_ui_users() {
  swagger_ui_enter_demo || return 1 ;
  swagger_ui_write_accounts "$(pwd)" none ;
  echo "The API of ${PROJECT_NAME} signs in no account now." ;
  cd ${WORKSPACE_ROOT}/${doc_name};
}
# cmd-tools-cancel-users.sh looks for the cancel by the plugin's name with its dashes (webship/workspace#1154).
function cancel_swagger-ui_users() { cancel_swagger_ui_users "$@" ; }

# What cmd-tools-swagger-ui.sh does for an API docs demo: the first of --operations, --info, --dist, --add-users,
# --cancel-users that was asked for; with none of them, where its docs page is and what it serves.
function swagger_ui_tool() {
  trim_project_name ;
  swagger_ui_enter_demo || exit 1 ;
  local project_path ; project_path="$(pwd)" ;
  local host ; host="$(swagger_ui_site_name "${project_path}").ddev.site" ;

  if [ "${ADD_USERS}" == 'yes' ] || [ "${CANCEL_USERS}" == 'yes' ] ; then
    set_swagger_ui_users ;
    if [ "${ADD_USERS}" == 'yes' ] ; then add_swagger_ui_users ; else cancel_swagger_ui_users ; fi
    exit $? ;
  fi

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    swagger_ui_ddev_locked ddev start -y < /dev/null || exit 1 ;
  fi
  swagger_ui_wait > /dev/null || { echo "The API docs demo of ${PROJECT_NAME} is not answering: ddev logs -s web shows why." ; exit 1 ; } ;

  if [ "${OPERATIONS}" == 'yes' ] ; then
    local spec ;
    for spec in library notes ; do
      swagger_ui_get "/openapi/${spec}.json" | python3 -c '
import json, sys
d = json.load(sys.stdin)
print("%s %s (OpenAPI %s)" % (d["info"]["title"], d["info"]["version"], d["openapi"]))
for path, item in d["paths"].items():
    for method, op in item.items():
        if method not in ("get", "put", "post", "delete", "patch", "options", "head"):
            continue
        lock = "  [needs authorization]" if op.get("security") else ""
        old = "  [deprecated]" if op.get("deprecated") else ""
        print("  %-7s %-28s %s%s%s" % (method.upper(), path, op.get("summary", ""), lock, old))
' ;
    done
  elif [ "${INFO}" == 'yes' ] ; then
    swagger_ui_versions ; echo ;
  elif [ -n "${DIST}" ] ; then
    swagger_ui_set_dist "${DIST}" || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: the API docs demo (${PROJECT_NAME})" ;
    echo "  the docs page:   https://${host} ($(swagger_ui_versions))" ;
    echo "  the address box: https://${host}/explore" ;
    echo "  the APIs:        https://${host}/openapi/library.json, https://${host}/openapi/notes.json" ;
    python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print("  its accounts:    %s" % (", ".join("%s (%s)" % (k, v.get("role")) for k, v in d.items()) or "none (cmd-tools-swagger-ui.sh '"${PROJECT_NAME}"' --add-users)"))' "${project_path}/site/accounts.json" 2>/dev/null ;
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of an API docs demo. The core's testing_configure calls this in the project folder
# once webship-js is scaffolded and before the dependencies are installed, for every project; a project this plugin
# did not build is left alone. The demo gets the pack, the tags, its accounts in the users registry, its address and a
# first feature.
#
# Every part is skipped when it is already there, so a second run adds what the first missed and never resets a suite.
function testing_configure_swagger_ui() {
  local project_path="$1";
  swagger_ui_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  API docs: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the API docs step pack (${SWAGGER_UI_STEPS_PACKAGE} ${SWAGGER_UI_STEPS_VERSION}).";
  local registry="" user v_pass v_key v_token ;
  set_swagger_ui_users ;
  for user in "${users[@]}" ; do
    v_pass="user_${user}_password"; v_key="user_${user}_key"; v_token="user_${user}_token";
    registry="${registry}${user}|${!v_pass}|${!v_key}|${!v_token}"$'\n' ;
  done
  users=() ;
  local site_name ; site_name="$(swagger_ui_site_name "${project_path}")" ;

  python3 - "${project_path}" "${SWAGGER_UI_STEPS_PACKAGE}" "${SWAGGER_UI_STEPS_VERSION}" "${registry}" "https://${site_name}.ddev.site" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, registry, address = sys.argv[1:6]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the API docs settings to.")
pad = world.group(1) + '  '
additions = []
if not re.search(r"^[ \t]*apiDocs:", src, re.M):
    additions += [
        pad + "// The API docs page: its path on the launch URL, and how long a step waits for it (seconds).",
        pad + "apiDocs: { path: process.env.API_DOCS_PATH || '/', wait: 20 },",
    ]
    print('  cucumber.js: the API docs page (/)')
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    rows = [r.split('|') for r in registry.splitlines() if r.strip()]
    additions += [
        pad + "// The accounts of the demo's API, by handle (cmd-tools-swagger-ui.sh --add-users): `I authorize \"<scheme>\" as \"<handle>\"`.",
        pad + "users: {",
    ]
    for handle, password, key, token in rows:
        additions.append(pad + "  %s: { username: '%s', password: process.env.API_PASSWORD || '%s', apiKey: '%s', token: '%s' }," % (handle, handle, password, key, token))
    additions.append(pad + "},")
    print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
if additions:
    src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')
# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the demo's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the demo (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature for the demo, when it has none yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/swagger-ui/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/api-docs.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/api-docs.feature" \
      && echo "  tests/features/api-docs.feature: a first feature for the docs page of the demo" ;
  fi
}
function testing_configure_swagger-ui() { testing_configure_swagger_ui "$@" ; }

# One ddev config, start, restart or delete at a time on this machine: each one can recreate DDEV's shared router,
# and two at once can leave it removed, taking every *.ddev.site address down. The lock is the one the dashboard and
# the core's ddev wrapper hold (WORKSPACE_DDEV_LOCK names another file); a caller that holds it already says so with
# DDEV_ROUTER_LOCK_HELD, and then it is not taken again. The wait for it is plugin_swagger_ui_lock_wait seconds
# (core/config/plugin.swagger-ui.settings.yml, 1800 by default). With no flock on the machine the command runs as before.
function swagger_ui_ddev_locked() {
  local lock="${WORKSPACE_DDEV_LOCK:-${WORKSPACE_ROOT}/.ddev-router.lock}" wait="${plugin_swagger_ui_lock_wait:-1800}" fd rc ;
  [[ "${wait}" =~ ^[0-9]+$ ]] || wait=1800 ;
  if [ -n "${DDEV_ROUTER_LOCK_HELD:-}" ] || ! command -v flock > /dev/null 2>&1 || ! { exec {fd}>> "${lock}" ; } 2> /dev/null ; then
    "$@" ;
    return $? ;
  fi
  if ! flock -x -n "${fd}" ; then
    echo "Waiting for another ddev config or start on this machine to finish (${lock})." ;
    if ! flock -x -w "${wait}" "${fd}" ; then
      exec {fd}>&- ;
      echo "The ddev lock ${lock} was not free after ${wait} s." ;
      return 1 ;
    fi
  fi
  ( exec {fd}>&- ; export DDEV_ROUTER_LOCK_HELD=1 ; "$@" ) ;
  rc=$? ;
  exec {fd}>&- ;
  return ${rc} ;
}
