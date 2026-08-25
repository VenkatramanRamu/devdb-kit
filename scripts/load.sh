#!/usr/bin/env bash
# Create the database and load schema/*.sql then seed/*.sql into it, in order.
# Filenames are numbered so the shell globs them in the right sequence.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

db_is_up || { echo "'$CONTAINER_NAME' is not running. Run ./scripts/up.sh first." >&2; exit 1; }

echo "creating database '$MYSQL_DATABASE'"
mysql_in -e "CREATE DATABASE IF NOT EXISTS \`$MYSQL_DATABASE\` \
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"

for f in "$root"/schema/*.sql "$root"/seed/*.sql; do
  [[ -e "$f" ]] || continue
  echo "  applying $(basename "$f")"
  mysql_in "$MYSQL_DATABASE" < "$f"
done

echo "done. schema and seed data are loaded into '$MYSQL_DATABASE'."
