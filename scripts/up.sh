#!/usr/bin/env bash
# Start the local MySQL container. Pass --fresh to wipe the data directory and
# initialise an empty database first.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

fresh=0
for arg in "$@"; do
  case "$arg" in
    --fresh) fresh=1 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

if container_exists; then
  echo "removing existing container '$CONTAINER_NAME'"
  docker rm -f "$CONTAINER_NAME" >/dev/null
fi

if [[ "$fresh" == 1 && -d "$data_dir" ]]; then
  echo "wiping $data_dir"
  find "$data_dir" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
fi
mkdir -p "$data_dir"

echo "starting '$CONTAINER_NAME' ($MYSQL_IMAGE) on localhost:$HOST_PORT"
docker run -d --name "$CONTAINER_NAME" \
  -v "$data_dir":/var/lib/mysql \
  -v "$root/config/my.cnf":/etc/my.cnf:ro \
  -e MYSQL_ROOT_PASSWORD="$MYSQL_ROOT_PASSWORD" \
  -e MYSQL_DATABASE="$MYSQL_DATABASE" \
  -p "$HOST_PORT":3306 \
  "$MYSQL_IMAGE" >/dev/null

wait_for_db
echo "MySQL is up. Load the demo data with ./scripts/load.sh, or open a shell with ./scripts/cli.sh"
