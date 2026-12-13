#!/usr/bin/env bash
# stooq-fetch.sh - fetch a stooq.pl page through their anti-bot proof-of-work.
# Usage: ./stooq-fetch.sh '/q/?s=pkn'
# Prints raw HTML/CSV to stdout. Solves the SHA-256 challenge when the gate is up;
# passes straight through when it is not. Requires: curl, sha256sum.
# NOTE: the CSV endpoint /q/d/l/ now returns "Odmowa dostępu" even after verify
# (account-gated) - use biznesradar.pl/notowania-historyczne/<TICKER> instead.
set -euo pipefail

path="${1:?usage: stooq-fetch.sh <path, e.g. /q/?s=pkn>}"
ua='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36'
url="https://stooq.pl${path}"
jar=$(mktemp)
trap 'rm -f "$jar"' EXIT

html=$(curl -sS -c "$jar" -b "$jar" -A "$ua" "$url")

if ! grep -q '/__verify' <<<"$html"; then
  printf '%s' "$html"
  exit 0
fi

c=$(sed -n 's/.*const c="\([^"]*\)",d=\([0-9]*\).*/\1/p' <<<"$html" | head -1)
d=$(sed -n 's/.*const c="\([^"]*\)",d=\([0-9]*\).*/\2/p' <<<"$html" | head -1)
if [ -z "$c" ] || [ -z "$d" ]; then
  echo "unrecognized challenge format" >&2
  exit 1
fi
target=$(printf '0%.0s' $(seq 1 "$d"))

if python3 -c 'print(1)' >/dev/null 2>&1; then
  n=$(python3 - "$c" "$target" <<'PY'
import hashlib, sys
c, target = sys.argv[1], sys.argv[2]
n = 0
while not hashlib.sha256(f"{c}{n}".encode()).hexdigest().startswith(target):
    n += 1
print(n)
PY
)
elif perl -MDigest::SHA=sha256_hex -e 'print 1' >/dev/null 2>&1; then
  n=$(perl -MDigest::SHA=sha256_hex -e '$c=shift;$t=shift;$n=0;$n++ until sha256_hex("$c$n")=~/^$t/; print $n' "$c" "$target")
else
  n=0
  while :; do
    h=$(printf '%s%s' "$c" "$n" | sha256sum | cut -d' ' -f1)
    case $h in
      "$target"*) break ;;
    esac
    n=$((n + 1))
  done
fi

curl -sS -c "$jar" -b "$jar" -A "$ua" -X POST 'https://stooq.pl/__verify' \
  --data-urlencode "c=$c" --data-urlencode "n=$n" -o /dev/null

curl -sS -c "$jar" -b "$jar" -A "$ua" "$url"
