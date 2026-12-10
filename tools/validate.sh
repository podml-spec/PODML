#!/bin/sh
# Validate every example against the PODML schema.
set -eu

here=$(dirname "$0")
root=$(cd "$here/.." && pwd)
schema="$root/schema/v1/podml.xsd"
status=0

for file in "$root"/examples/*.xml; do
    name=$(basename "$file")
    if output=$(xmllint --noout --schema "$schema" "$file" 2>&1); then
        printf 'ok    %s\n' "$name"
    else
        printf 'FAIL  %s\n' "$name"
        printf '%s\n' "$output" | sed 's/^/      /'
        status=1
    fi
done

if command -v python3 >/dev/null 2>&1; then
    if python3 "$root/tools/check-readme.py"; then
        printf 'ok    README complex example matches examples/11-complex.xml\n'
    else
        printf 'FAIL  README complex example is out of sync\n'
        status=1
    fi
fi

exit "$status"
