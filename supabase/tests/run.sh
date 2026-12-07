#!/usr/bin/env bash
# Runs the FairGram database tests on a plain Postgres (15 or newer).
#
# It makes a fresh database, loads the Supabase auth stand-in, every
# migration in order and the test helpers, then runs each *.test.sql file.
# The first failure stops the run with a non-zero exit code.
#
# Connection settings come from the usual Postgres variables, for example
# (Git Bash):
#   PGHOST=localhost PGPORT=5432 PGUSER=postgres PGPASSWORD=postgres \
#     bash supabase/tests/run.sh
# Never point this at the real Supabase project: it drops and recreates the
# test database (fairgram_test, or $TEST_DB).
set -euo pipefail

cd "$(dirname "$0")/.."   # the supabase/ folder
DB="${TEST_DB:-fairgram_test}"

psql_file() {
  psql -X -q -v ON_ERROR_STOP=1 -d "$DB" -f "$1"
}

echo "== fresh database $DB"
psql -X -q -v ON_ERROR_STOP=1 -d postgres \
  -c "drop database if exists $DB" \
  -c "create database $DB"

echo "== auth stub"
psql_file tests/auth_stub.sql

for f in migrations/*.sql; do
  echo "== migration $f"
  psql_file "$f"
done

echo "== test helpers and starting data"
psql_file tests/helpers.sql

for f in tests/*.test.sql; do
  echo "== $f"
  psql_file "$f"
done

echo "All database tests passed."
