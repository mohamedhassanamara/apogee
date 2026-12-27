#!/bin/bash
# Everything that must pass before a commit. Independent parts run side by side.
cd "$(dirname "$0")/.." || exit 1
out=$(mktemp -d); pids=(); names=()
part() { local n=$1; shift; ( "$@" >"$out/$n" 2>&1 ) & pids+=($!); names+=("$n"); }
part format dart format --output=none --set-exit-if-changed lib test tool
[ -f web_dashboard/package.json ] && part web bash -c 'cd web_dashboard && npm run -s typecheck && npm test -s'
part strings dart run tool/i18n.dart --check
part dart bash -c 'flutter analyze && flutter test --concurrency=8 --exclude-tags=slow'
fail=0
for i in "${!pids[@]}"; do
  if wait "${pids[$i]}"; then echo "ok    ${names[$i]}  $(tail -1 "$out/${names[$i]}")"; else fail=1; echo "FAIL  ${names[$i]}"; tail -60 "$out/${names[$i]}"; fi
done
rm -r "$out"; exit $fail
