#!/usr/bin/env bash
#
# A student's lab folder is a clone of this repository with their personal
# log, practice area and private notes inside it. This checks that Git can
# never see those folders, so they cannot be committed or pushed here.
#
# Run it from anywhere inside the repository: tests/check-ignore.sh

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

status=0

for path in \
    log/dossier.md \
    log/curriculum.md \
    log/scoreboard.md \
    log/journal.md \
    log/machine-changes.md \
    log/lessons/001-first-lesson.md \
    sandbox/practice.txt \
    sandbox/deep/er/file \
    private/notes.md
do
    if ! git check-ignore -q -- "$path"; then
        echo "not ignored: $path"
        status=1
    fi
done

tracked="$(git ls-files -- log sandbox private)"
if [ -n "$tracked" ]; then
    echo "tracked files inside a personal folder:"
    echo "$tracked"
    status=1
fi

if [ "$status" -eq 0 ]; then
    echo "check-ignore: ok"
else
    echo "check-ignore: failed"
fi
exit "$status"
