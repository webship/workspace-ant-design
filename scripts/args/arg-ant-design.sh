#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Add the test app of the step pack: an admin demo with a sign-up form, pickers, a table of users, windows, messages, tabs, menus and uploads. Without it the app with a first page, to add your own pages to.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Accepted for the Build menu: the app has no accounts, so nothing is added.')
parser.add_argument('-v', '--antd-version',
                    default="",
                    help='The release of the component set, 6.7.4 (the current one) by default. Example: --antd-version 6.7.4')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the app in a browser when it is ready.')
ARGEOF
