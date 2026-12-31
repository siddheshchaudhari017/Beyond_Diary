#!/bin/sh
# Restores a backup into a NEW, EMPTY database. It never overwrites one.
#
#   DATABASE_URL=<the empty database> infra/restore.sh <file>
#
# Then point the API and worker to the restored database.
set -eu
file=${1:?Give the backup file}
: "${DATABASE_URL:?Set DATABASE_URL}"
# Options come before the address: psql on Windows ignores them otherwise.
tables=$(psql -XtA -v ON_ERROR_STOP=1 -c "SELECT count(*) FROM pg_tables WHERE schemaname NOT IN ('pg_catalog','information_schema')" "$DATABASE_URL") || {
  echo "Could not read the database. Nothing was changed." >&2
  exit 1
}
tables=$(printf %s "$tables" | tr -d '\r')
if [ "$tables" != 0 ]; then
  echo "This database already has $tables tables. Nothing was changed." >&2
  exit 1
fi
pg_restore --exit-on-error --single-transaction --no-owner --no-privileges --dbname="$DATABASE_URL" "$file"
psql -XtA -v ON_ERROR_STOP=1 -c "SELECT 'restored: ' || (SELECT count(*) FROM users) || ' users, ' || (SELECT count(*) FROM entries) || ' entries, migration ' || (SELECT max(name) FROM schema_migrations)" "$DATABASE_URL"
