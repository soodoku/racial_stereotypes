#!/bin/sh
set -eu
mkdir -p data/raw
while read -r year blob name; do
  file=data/raw/$year.dta
  if [ ! -f "$file" ]; then
    repo=${ANES_REPO:-../partisan_gap}
    if git -C "$repo" cat-file -e "$blob" 2>/dev/null; then
      git -C "$repo" cat-file blob "$blob" > "$file.tmp"
    else
      ref=dfe830b91d3ab57ac7d86cc15f50287097f6edfe
      url=https://raw.githubusercontent.com/soodoku/partisan_gap/$ref/data/anes
      curl -fsSL --retry 3 "$url/anes_$year/$name" -o "$file.tmp"
    fi
    test "$(git hash-object "$file.tmp")" = "$blob"
    mv "$file.tmp" "$file"
  fi
  test "$(git hash-object "$file")" = "$blob"
done < docs/inputs.tsv
