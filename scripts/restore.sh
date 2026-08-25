#!/usr/bin/env bash
# Restore a snapshot over the current data directory. Pick from the list, or
# pass a snapshot path as the first argument.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

archive="${1:-}"
if [[ -z "$archive" ]]; then
  shopt -s nullglob
  snaps=("$snapshot_dir"/snapshot-*.tar.gz)
  shopt -u nullglob
  [[ "${#snaps[@]}" -gt 0 ]] || { echo "no snapshots in $snapshot_dir" >&2; exit 1; }
  echo "choose a snapshot to restore:"
  select s in "${snaps[@]}"; do
    [[ -n "$s" ]] && { archive="$s"; break; }
  done
fi
[[ -f "$archive" ]] || { echo "no such snapshot: $archive" >&2; exit 1; }

read -r -p "This overwrites the current database with $(basename "$archive"). Continue? [y/N] " ok
[[ "$ok" =~ ^[Yy]$ ]] || { echo "cancelled"; exit 1; }

was_running=0
db_is_up && was_running=1
if container_exists; then
  docker stop "$CONTAINER_NAME" >/dev/null 2>&1 || true
fi

echo "restoring data directory from $(basename "$archive")"
docker run --rm -v "$data_dir":/data -v "$snapshot_dir":/out alpine \
  sh -c "find /data -mindepth 1 -maxdepth 1 -exec rm -rf {} + && tar -xzf /out/$(basename "$archive") -C /data"

if container_exists; then
  docker start "$CONTAINER_NAME" >/dev/null
  [[ "$was_running" == 1 ]] && wait_for_db
fi

echo "restored from $(basename "$archive")"
