#!/usr/bin/env bash

# Installed by the Ant Design plugin (plugins.sh --install ant-design); __WORKSPACE__ is the workspace it was installed into.
#
# The tools of an Ant Design app of this workspace, in its container: what the app is, npm in its folder, a new build, a
# restart, the log, and the files its build serves.

# Bootstrap.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

distribution_name="ant-design";

ARGPARSE_DESCRIPTION="The tools of an Ant Design app of __WORKSPACE__: status, npm, the build, the log, the files it serves"
source ${WORKSPACE_SCRIPTS}/plugins/ant-design/args/arg-ant-design-cli.sh || exit 1 ;

shift $#;

ant_design_cli_tool ;
