#!/bin/bash
# Line coverage of lib/domain, generated files excluded.
cd "$(dirname "$0")/.." || exit 1
flutter test --coverage --concurrency=8 test/domain test/data -r failures-only >/dev/null || exit 1
awk -F: '/^SF:/{f=$2; keep=(f ~ /lib\/domain/ && f !~ /gen\.dart/)} /^DA:/&&keep{split($2,a,","); t[f]++; T++; if(a[2]>0){h[f]++; H++}} END{for(f in t) printf "%5.1f%%  %s\n", 100*h[f]/t[f], f; printf "%5.1f%%  TOTAL domain\n", 100*H/T}' coverage/lcov.info | sort -n
