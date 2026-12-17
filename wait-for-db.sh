#!/bin/sh
# Wait for Postgres to accept connections. A database with App Sleeping on
# can take a while to wake, and a single pg_isready fails right away.
timeout_seconds="${DB_WAIT_TIMEOUT_SECONDS:-180}"
interval_seconds=5
waited=0

until pg_isready --timeout=5 --dbname="$DATABASE_URL"; do
  if [ "$waited" -ge "$timeout_seconds" ]; then
    echo "Database not ready after ${timeout_seconds}s, giving up."
    exit 1
  fi
  echo "Database not ready, retrying in ${interval_seconds}s (${waited}s waited)."
  sleep "$interval_seconds"
  waited=$((waited + interval_seconds))
done
