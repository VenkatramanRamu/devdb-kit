#!/usr/bin/env bash
# Dump schema and/or data from a source MySQL server into ./dumps.
# Connection details come from the SRC_* variables (see .env.example); the
# password is prompted for and never written to disk or committed.
#
#   ./scripts/export.sh schema   # structure only
#   ./scripts/export.sh data     # rows only
#   ./scripts/export.sh all      # both (default)
#
# Use a read-only account for the source. The schema dump is rewritten to use
# your local database name so it loads straight into this dev setup.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

mode="${1:-all}"
case "$mode" in
  schema|data|all) ;;
  *) echo "usage: export.sh [schema|data|all]" >&2; exit 2 ;;
esac

: "${SRC_HOST:?set SRC_HOST (source server host) in .env}"
SRC_PORT="${SRC_PORT:-3306}"
: "${SRC_USER:?set SRC_USER (a read-only account) in .env}"
: "${SRC_DB:?set SRC_DB (database to export) in .env}"

read -r -s -p "password for $SRC_USER@$SRC_HOST: " SRC_PASSWORD; echo

dumps="$root/dumps"; mkdir -p "$dumps"
today="$(date +%F)"

# mysqldump runs inside the mysql image, so the host needs nothing but docker.
dump() {
  docker run --rm -e MYSQL_PWD="$SRC_PASSWORD" "$MYSQL_IMAGE" \
    mysqldump -h "$SRC_HOST" -P "$SRC_PORT" -u "$SRC_USER" \
    --skip-lock-tables --set-gtid-purged=OFF "$@" "$SRC_DB"
}

if [[ "$mode" == schema || "$mode" == all ]]; then
  out="$dumps/schema-$today.sql"
  echo "exporting schema -> $out"
  dump --no-data --no-create-db > "$out"
  # Point the dump at the local database name instead of the source's.
  # -i.bak keeps this working on both GNU sed and the BSD sed on macOS.
  sed -i.bak "s/\`$SRC_DB\`/\`$MYSQL_DATABASE\`/g" "$out" && rm -f "$out.bak"
  # A fresh dev database does not need the source's AUTO_INCREMENT counters.
  sed -i.bak 's/ AUTO_INCREMENT=[0-9]*//g' "$out" && rm -f "$out.bak"
fi

if [[ "$mode" == data || "$mode" == all ]]; then
  out="$dumps/data-$today.sql"
  echo "exporting data -> $out"
  dump --no-create-info > "$out"
fi

echo "done. dumps are in ./dumps (gitignored)."
