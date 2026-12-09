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

exit "$status"
