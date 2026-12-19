#!/usr/bin/env bash

# workspace-name: Meteor (the framework's skeleton, with the test app)

# Installed by the Meteor plugin (plugins.sh --install meteor); __WORKSPACE__ is the workspace it was installed into.
#
# Build an app of Meteor, the full-stack JavaScript framework, in containers: the framework's own tool (downloaded
# into the project, with its own Node.js and MongoDB server) makes the skeleton with the framework's own templates
# (meteor create --blaze) in a generic project at https://<name>.ddev.site. With --install the test app of the step
# pack (the standard login buttons, roles, a shared task list with its server methods, the mail of the accounts),
# built for production and served; with --add-users its default accounts administrator, editor and viewer.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="meteor";
distribution_title="Meteor";
distribution_webroot="";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/meteor/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/meteor/args/arg-meteor.sh || exit 1 ;

shift $#;

meteor_build ;
