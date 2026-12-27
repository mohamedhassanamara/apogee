#!/bin/bash
# Starts the dev server in the background and returns as soon as it answers. usage: tool/dev.sh PORT [dev_server options]
cd "$(dirname "$0")/.." || exit 1
port=$1; shift; log=${TMPDIR:-/tmp}/apogee-dev-$port.log
nohup dart run tool/dev_server.dart --port "$port" "$@" >"$log" 2>&1 </dev/null &
pid=$!
for _ in $(seq 1 120); do
  grep -q '"ready"' "$log" && { echo "ready on $port (pid $pid)"; exit 0; }
  kill -0 $pid 2>/dev/null || break
  sleep 0.25
done
echo "did not start"; head -20 "$log"; exit 1
