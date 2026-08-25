#!/usr/bin/env bash
# Snapshot the database by archiving its data directory. The container is
# stopped first so the files are consistent, then restarted.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

mkdir -p "$snapshot_dir"
ts="$(date +%Y%m%d-%H%M%S)"
name="snapshot-$ts.tar.gz"

was_running=0
if db_is_up; then
  was_running=1
  echo "stopping '$CONTAINER_NAME'"
  docker stop "$CONTAINER_NAME" >/dev/null
fi

echo "archiving data directory -> $snapshot_dir/$name"
# Archive from a small helper image so this behaves the same on Windows, macOS
# and Linux and keeps the file ownership the mysql container expects.
docker run --rm -v "$data_dir":/data -v "$snapshot_dir":/out alpine \
  tar -czf "/out/$name" -C /data .

if [[ "$was_running" == 1 ]]; then
  echo "restarting '$CONTAINER_NAME'"
  docker start "$CONTAINER_NAME" >/dev/null
  wait_for_db
fi

echo "snapshot saved: $snapshot_dir/$name"
