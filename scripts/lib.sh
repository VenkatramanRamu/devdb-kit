#!/usr/bin/env bash
# Shared config and helpers. The other scripts source this file.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Load .env if it exists, otherwise use the defaults below.
if [[ -f "$root/.env" ]]; then
  set -a
  # shellcheck source=/dev/null
  source "$root/.env"
  set +a
fi

CONTAINER_NAME="${CONTAINER_NAME:-devdb}"
MYSQL_IMAGE="${MYSQL_IMAGE:-mysql:8.0}"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-change-me}"  # local dev container only
MYSQL_DATABASE="${MYSQL_DATABASE:-appdb}"
HOST_PORT="${HOST_PORT:-3307}"

data_dir="$root/data"
snapshot_dir="$root/snapshots"

# mysql, mysqldump and mysqladmin all run inside the container, so the host
# only needs docker installed. MYSQL_PWD avoids the "password on the command
# line is insecure" warning.
mysql_in() {
  docker exec -i -e MYSQL_PWD="$MYSQL_ROOT_PASSWORD" "$CONTAINER_NAME" mysql -uroot "$@"
}

db_is_up() {
  docker exec -e MYSQL_PWD="$MYSQL_ROOT_PASSWORD" "$CONTAINER_NAME" \
    mysqladmin ping -uroot --silent >/dev/null 2>&1
}

container_exists() {
  docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"
}

wait_for_db() {
  printf 'waiting for MySQL'
  for _ in $(seq 1 60); do
    if db_is_up; then printf ' ok\n'; return 0; fi
    printf '.'; sleep 2
  done
  printf '\nMySQL did not come up in time\n' >&2
  return 1
}
