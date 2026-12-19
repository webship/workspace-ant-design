#!/usr/bin/env bash

# workspace-name: Ant Design (an app of the component set, with the test app)

# Installed by the Ant Design plugin (plugins.sh --install ant-design); __WORKSPACE__ is the workspace it was installed into.
#
# Build an app of the Ant Design component set in containers: React with Vite and the component set at a pinned
# release, in a generic project at https://<name>.ddev.site, built and served by the small server of the step pack.
# With --install the test app of the step pack (an admin demo: a form, pickers, a table, windows, messages, tabs, menus
# and uploads); without it a first page to build on. The app has no accounts.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="ant-design";
distribution_title="Ant Design";
distribution_webroot="";

ARGPARSE_DESCRIPTION="Build an ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/ant-design/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/ant-design/args/arg-ant-design.sh || exit 1 ;

shift $#;

ant_design_build ;
