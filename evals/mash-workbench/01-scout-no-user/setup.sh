# shellcheck shell=bash
set -e
git init -q -b main .
mkdir -p tests
printf '0.4.1\n' > VERSION
printf '#!/usr/bin/env bash\necho ok\n' > tests/run.sh
git add -A
git commit -q -m "project with no tooling backlog yet"
