#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The Ant Design project in this workspace.')
parser.add_argument('-n', '--npm',
                    default="_none_",
                    help='npm in the app folder of the web container, with its arguments. A value that starts with a dash is joined to the flag with =. Example: --npm "ls antd"')
parser.add_argument('-b', '--build',
                    action='store_true',
                    default=False,
                    help='Build the app again and serve it.')
parser.add_argument('-r', '--restart',
                    action='store_true',
                    default=False,
                    help='Start the app\'s server again.')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the web container\'s log.')
parser.add_argument('--files',
                    action='store_true',
                    default=False,
                    help='List the files the build serves (with their sizes) and the server\'s answer, to compare test runs.')
ARGEOF
