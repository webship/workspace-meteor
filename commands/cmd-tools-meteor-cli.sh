#!/usr/bin/env bash

# Installed by the Meteor plugin (plugins.sh --install meteor); __WORKSPACE__ is the workspace it was installed into.
#
# The framework's tool for a Meteor app of this workspace, in its container: what the app is, a command of the tool,
# its npm, a new production build, a restart, the log, what the test app holds, and the default accounts.

# Bootstrap.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

distribution_name="meteor";

ARGPARSE_DESCRIPTION="Run the framework's tool for a Meteor app of __WORKSPACE__: status, a command of the tool, npm, the production build, the log, the default accounts"
source ${WORKSPACE_SCRIPTS}/plugins/meteor/args/arg-meteor-cli.sh || exit 1 ;

shift $#;

meteor_cli_tool ;
