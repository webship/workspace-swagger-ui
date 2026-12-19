#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Serve the API docs demo of the step pack in the project: the docs page (swagger-ui-dist, from npm) for two small made-up APIs, the Library API and the Notes API. Without it the project only.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, give the API its accounts administrator, editor and viewer (the workspace\'s password; a made-up API key and token each).')
parser.add_argument('-d', '--dist',
                    default="",
                    help='With --install, serve this release of the docs page instead of the newest one the demo allows. Example: --dist 5.36.0')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the docs page in a browser when the project is ready.')
ARGEOF
