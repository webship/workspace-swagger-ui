#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='An API docs demo project of this folder (built by cmd-swagger-ui-project.sh).')
parser.add_argument('-o', '--operations',
                    action='store_true',
                    default=False,
                    help='List the operations of the demo\'s APIs: method, path, summary, and which need authorization.')
parser.add_argument('--info',
                    action='store_true',
                    default=False,
                    help='Say which release of the docs page the demo serves.')
parser.add_argument('-d', '--dist',
                    default="",
                    help='Serve another release of the docs page (swagger-ui-dist from npm), then start the demo again. Example: --dist 5.36.0, or --dist latest')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Give the API its accounts administrator, editor and viewer again.')
parser.add_argument('-x', '--cancel-users',
                    action='store_true',
                    default=False,
                    help='Take the accounts away (the API then refuses every sign-in).')
ARGEOF
