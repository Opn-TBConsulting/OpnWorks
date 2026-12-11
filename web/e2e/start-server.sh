#!/usr/bin/env bash
set -eu
# Only clean up resources that this process created. No app, migration or truncate runs on the maintenance DB.
[[ $OW_E2E_DB_NAME =~ ^ow_e2e_[0-9a-f]{20}$ ]]
createdb --maintenance-db="$OW_E2E_MAINTENANCE_URL" --template=template0 "$OW_E2E_DB_NAME"
cleanup() {
  dropdb --maintenance-db="$OW_E2E_MAINTENANCE_URL" --force "$OW_E2E_DB_NAME"
  # Roles are the cluster's: the query role a migration made, and the owner role the server made for itself.
  psql -Xq "$OW_E2E_MAINTENANCE_URL" -v ON_ERROR_STOP=1 -c "DROP ROLE IF EXISTS ${OW_E2E_DB_NAME}_query" -c "DROP ROLE IF EXISTS ${OW_E2E_DB_NAME}_owner"
  if [[ ${owns_dir:-} ]]; then rm -rf -- "$OW_E2E_RUN_DIR"; fi
}
trap cleanup EXIT
[[ $(psql -XAt "$OW_DATABASE_URL" -c 'select current_database()') == "$OW_E2E_DB_NAME" ]]
mkdir -m 700 "$OW_E2E_RUN_DIR"
owns_dir=1
"$(dirname "$0")/../../backend/bin/opnworks" &
server=$!
trap 'kill -TERM "$server" 2>/dev/null || true; wait "$server" || true; exit 0' TERM INT
wait "$server"
