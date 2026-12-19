#!/usr/bin/env bash

# Installed by the API docs plugin (plugins.sh --install swagger-ui); __WORKSPACE__ is the workspace it was installed
# into.
#
# An API docs demo project of this folder: where its docs page is and what it serves, the operations of its APIs, the
# release of its docs page (and another release), its accounts. Nothing here runs on the host: the requests go from the
# project's web container.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="swagger-ui";

ARGPARSE_DESCRIPTION="Check an API docs demo of __WORKSPACE__: where its docs page is, the operations of its APIs, the release of its docs page (or another one), its accounts"
# The args file comes with the plugin: core/scripts/plugins/swagger-ui/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/swagger-ui/args/arg-swagger-ui-tool.sh || exit 1 ;

shift $#;

swagger_ui_tool ;
