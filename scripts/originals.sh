#!/bin/sh
set -eu
mkdir -p original
while read -r name url hash; do
  file=original/$name
  if [ ! -f "$file" ]; then
    curl -fsSL --retry 3 "$url" -o "$file.tmp"
    printf '%s  %s\n' "$hash" "$file.tmp" | shasum -a 256 -c -
    mv "$file.tmp" "$file"
  fi
  printf '%s  %s\n' "$hash" "$file" | shasum -a 256 -c -
done < docs/osf.tsv
