#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The Meteor project in this workspace.')
parser.add_argument('-t', '--meteor',
                    default="_none_",
                    help='A command of the framework\'s tool and its arguments, run in the app folder of the web container (list, add <package>, --version ...). A value that starts with a dash is joined to the flag with =. Example: --meteor list')
parser.add_argument('-n', '--npm',
                    default="_none_",
                    help='npm of the framework\'s tool in the app folder, with its arguments. Example: --npm "ls jquery"')
parser.add_argument('-b', '--build',
                    action='store_true',
                    default=False,
                    help='Build the app for production again (meteor build) and serve the new build.')
parser.add_argument('-r', '--restart',
                    action='store_true',
                    default=False,
                    help='Start the database and the app again.')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the web container\'s log.')
parser.add_argument('--counts',
                    action='store_true',
                    default=False,
                    help='Say what the test app holds (the accounts and the tasks), to compare test runs.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Make the default accounts administrator, editor and viewer again (their passwords and roles back).')
parser.add_argument('-x', '--cancel-users',
                    action='store_true',
                    default=False,
                    help='Remove the default accounts from the app.')
ARGEOF
