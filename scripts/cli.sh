#!/usr/bin/env bash
# Open an interactive mysql shell inside the container.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

exec docker exec -it -e MYSQL_PWD="$MYSQL_ROOT_PASSWORD" \
  "$CONTAINER_NAME" mysql -uroot "$MYSQL_DATABASE"
