#!/usr/bin/env bash

# workspace-name: API docs page (an API docs demo, with its accounts)

# Installed by the API docs plugin (plugins.sh --install swagger-ui); __WORKSPACE__ is the workspace it was installed
# into.
#
# Build an API docs demo project in containers: a generic project at https://<name>.ddev.site. With --install the demo
# of the step pack: the docs page most OpenAPI services serve (the swagger-ui-dist package from npm) for two small
# made-up APIs it answers itself; with --add-users the accounts its API signs in (administrator, editor, viewer: the
# workspace's password, a made-up API key and token each); --dist <release> serves another release of the docs page.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="swagger-ui";
distribution_title="API docs page";
distribution_webroot="";

ARGPARSE_DESCRIPTION="Build an API docs demo project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/swagger-ui/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/swagger-ui/args/arg-swagger-ui.sh || exit 1 ;

shift $#;

swagger_ui_build ;
