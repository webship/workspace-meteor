#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Add the test app of the step pack to the skeleton (the standard login buttons, roles, a shared task list with its server methods, the mail of the accounts), build it for production and serve it. Without it the skeleton as it comes, not built yet.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, make the default accounts administrator, editor and viewer (each its own role, @example.com, the workspace\'s shared password). What the test scenarios log in as.')
parser.add_argument('-v', '--meteor-version',
                    default="",
                    help='The release of the framework\'s tool, 3.6.4 (the current one) by default. Example: --meteor-version 3.6.4')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the app in a browser when it is ready.')
ARGEOF
