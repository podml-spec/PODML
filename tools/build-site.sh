#!/bin/sh
# Render the specification, examples, and schema into a static site.
#
# The Markdown is converted with pandoc; the examples and the schema are
# copied alongside so every relative link keeps working.
set -eu

here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH= cd -- "$here/.." && pwd)
site="$root/_site"

rm -rf "$site"
mkdir -p "$site/spec/v1" "$site/examples" "$site/schema/v1"

cp "$here/site/style.css" "$site/style.css"
cp "$root/CNAME" "$site/CNAME"
cp "$root"/examples/*.xml "$site/examples/"
cp "$root/schema/v1/podml.xsd" "$site/schema/v1/"
cp "$root/llms.txt" "$site/llms.txt"
cp "$root/spec/v1/index.md" "$site/spec/v1/index.md"
cp "$root/CHANGELOG.md" "$site/CHANGELOG.md"
: > "$site/.nojekyll"

{
    echo "# PODML 1 — full text"
    echo
    echo "> Generated from the repository. The HTML versions are at"
    echo "> <https://podml.org/>."
    echo
    echo "## Specification"
    echo
    cat "$root/spec/v1/index.md"
    echo
    echo "## Schema"
    echo
    echo '```xml'
    cat "$root/schema/v1/podml.xsd"
    echo '```'
    echo
    echo "## Examples"
    echo
    cat "$root/examples/README.md"
} > "$site/llms-full.txt"

authors=$(pandoc --from=gfm --to=html5 --wrap=none "$root/AUTHORS" \
    | sed -E 's#<a href="mailto:([^"]+)">[^<]*</a>#\&lt;\1\&gt;#g')

render() {
    file=$1
    title=$2
    relative=$3
    target=$4
    pandoc --from=gfm --to=html5 --standalone \
        --highlight-style=tango \
        --template="$here/site/template.html" \
        --variable "root=$relative" \
        --variable "authors=$authors" \
        --metadata "title=$title" \
        "$file" -o "$target"
}

render "$root/README.md" "PODML — Podcast Markup Language" "./" "$site/index.html"
render "$root/spec/v1/index.md" "PODML 1 — Specification" "../../" "$site/spec/v1/index.html"
render "$root/examples/README.md" "PODML examples" "../" "$site/examples/index.html"

cat > "$site/spec/index.html" <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>PODML specification</title>
<meta http-equiv="refresh" content="0; url=v1/index.html">
</head>
<body>
<p><a href="v1/index.html">PODML 1 specification</a></p>
</body>
</html>
EOF

echo "site built in $site"
