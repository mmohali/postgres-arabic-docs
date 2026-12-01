#!/usr/bin/env bash
set -euo pipefail

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repository_root=$(CDPATH= cd -- "$script_dir/.." && pwd)
postgres_checkout=${1:-"$repository_root/../postgresql-19"}
output_directory=${2:-"$repository_root/_site"}
shared_project_root=${3:-}
metadata_file="$repository_root/doc/upstream.json"
translated_source="$repository_root/doc/src/sgml"

# Homebrew installs the XML catalog outside macOS's default search path.
if [[ -z ${XML_CATALOG_FILES:-} && -f /opt/homebrew/etc/xml/catalog ]]; then
  export XML_CATALOG_FILES=/opt/homebrew/etc/xml/catalog
fi

if [[ ! -d "$postgres_checkout/.git" ]]; then
  echo "PostgreSQL checkout not found: $postgres_checkout" >&2
  exit 1
fi

if [[ -e "$output_directory" ]]; then
  echo "Output path already exists; choose an empty path: $output_directory" >&2
  exit 1
fi

source_revision=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["commit"])' "$metadata_file")
if ! git -C "$postgres_checkout" cat-file -e "$source_revision^{commit}"; then
  echo "The PostgreSQL checkout does not contain $source_revision" >&2
  exit 1
fi

build_workspace=$(mktemp -d)
cleanup() {
  rm -rf -- "$build_workspace"
}
trap cleanup EXIT

if [[ -n "$shared_project_root" ]]; then
  glossary_html="$shared_project_root/glossary/glossary.html"
elif [[ -f "$repository_root/glossary/glossary.html" ]]; then
  glossary_html="$repository_root/glossary/glossary.html"
else
  glossary_html="$build_workspace/glossary.html"
  if ! git -C "$repository_root" show origin/main:glossary/glossary.html > "$glossary_html"; then
    echo "Canonical glossary not found. Fetch origin/main or pass a main-branch checkout as the third argument." >&2
    exit 1
  fi
fi

if [[ ! -f "$glossary_html" ]]; then
  echo "Canonical glossary not found: $glossary_html" >&2
  exit 1
fi

git -C "$postgres_checkout" archive "$source_revision" | tar -xf - -C "$build_workspace"
cp -R "$translated_source/." "$build_workspace/doc/src/sgml/"

(
  cd "$build_workspace"
  ./configure --without-icu --without-readline --without-zlib
  make -C doc/src/sgml html
)

mkdir -p "$output_directory/19" "$output_directory/glossary"
cp -R "$repository_root/site/." "$output_directory/"
cp -R "$build_workspace/doc/src/sgml/html/." "$output_directory/19/"
cp "$glossary_html" "$output_directory/glossary/index.html"

echo "Built PostgreSQL 19 Arabic documentation site at $output_directory"

