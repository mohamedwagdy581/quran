#!/bin/bash
# Compares the QuranEnc versions written in the app with the published ones.
# QuranEnc asks for this before every release. Exits 1 on a difference.
cd "$(dirname "$0")/.." || exit 1
list=$(curl -sf -m 30 https://quranenc.com/api/v1/translations/list) || { echo "QuranEnc did not answer"; exit 1; }

ours=$(sed -nE "s/^ *[a-z]+\('([a-z_]+)', '[^']*', '[^']*', '([0-9.]+)'.*/\1 \2/p" lib/features/translation/domain/translation.dart)
tafsir=$(sed -nE "s/.*version = '([0-9.]+)'.*/\1/p" lib/features/tafsir/domain/tafsir_repo.dart)
[ "$(wc -l <<<"$ours")" -eq 5 ] && [ -n "$tafsir" ] || { echo "Could not read our versions"; exit 1; }

status=0
while read -r key version; do
  theirs=$(jq -r --arg k "$key" '.translations[] | select(.key == $k) | .version' <<<"$list")
  if [ -z "$theirs" ]; then
    echo "$key: ours $version, not in the list: check by hand on https://quranenc.com"
  elif [ "$theirs" = "$version" ]; then
    echo "$key: $version, up to date"
  else
    echo "$key: ours $version, QuranEnc has $theirs"
    status=1
  fi
done <<<"$ours
arabic_mokhtasar $tafsir"
exit $status
