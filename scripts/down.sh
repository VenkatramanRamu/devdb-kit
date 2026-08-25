#!/usr/bin/env bash
# Stop and remove the container. The data directory is left intact, so
# ./scripts/up.sh brings the same database back.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if container_exists; then
  docker rm -f "$CONTAINER_NAME" >/dev/null
  echo "removed '$CONTAINER_NAME' (data kept in $data_dir)"
else
  echo "'$CONTAINER_NAME' is not running"
fi
