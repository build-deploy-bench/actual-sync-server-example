#!/bin/sh
# Start command of the image. The start marker is printed before Node starts, so module loading and the
# database migrations count as app boot on every provider.
set -eu

# Each marker carries the wall-clock time in epoch milliseconds, so a parser does not depend on the time at which
# the provider received the log line. A `date` without %N (BusyBox) falls back to whole seconds.
mark() {
  now="$(date +%s%3N)"
  case "$now" in *[!0-9]*) now="$(date +%s)000" ;; esac
  printf '::bench::%s %s\n' "$1" "$now"
  # The app prints the marker again on its first /version request (packages/sync-server/src/app.ts).
  [ "$1" != start ] || export BENCH_START_MS="$now"
}

mark start
exec node build/app.js
