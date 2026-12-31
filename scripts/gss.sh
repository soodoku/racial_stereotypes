#!/bin/sh
set -eu
mkdir -p data/raw
while read -r year hash; do
  file="data/raw/gss$year.dta"
  if [ ! -f "$file" ]; then
    cache="${GSS_CACHE:-data/raw}/$year.zip"
    if [ ! -f "$cache" ]; then
      cache="$file.zip.tmp"
      curl -fsSL --retry 3 "https://gss.norc.org/content/dam/gss/get-the-data/documents/stata/${year}_stata.zip" -o "$cache"
    fi
    unzip -p "$cache" "$year/GSS$year.dta" > "$file.tmp"
    printf '%s  %s\n' "$hash" "$file.tmp" | shasum -a 256 -c -
    mv "$file.tmp" "$file"
    if [ "$cache" = "$file.zip.tmp" ]; then rm "$cache"; fi
  fi
  printf '%s  %s\n' "$hash" "$file" | shasum -a 256 -c -
done <<'HASHES'
2022 334ac5a7d7623e779800dedf5b1b39e3b6883c5d2bac6a26302b3b3f26773148
2024 1a97ee856ed245e2ffe96f929b168e0c6c6fbe5cf098654a16099b29cbdbda0a
HASHES
