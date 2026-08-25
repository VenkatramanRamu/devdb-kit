# devdb-kit

A small toolkit for running a project's MySQL database locally in Docker. One command stands up a fresh MySQL 8, loads a schema and a small seed dataset, and lets you snapshot the whole thing so you can experiment and roll back. It also has an export script for pulling a schema and data down from a real server.

It's just Bash, Docker, and `mysqldump`. The only thing you need installed on your machine is Docker; MySQL itself never touches the host.

> This is a generic version of the local-database setup I use across a multi-app EdTech platform at work, with the company-specific schema and hosts stripped out. It ships with a small demo schema so it runs out of the box. Point it at your own database when you're ready.

---

## Why

Getting a realistic database onto a new laptop is usually a pile of half-remembered `mysqldump` flags and a wiki page that's out of date. This wraps that into a few scripts so it's the same every time:

- **One command up.** A fresh, configured MySQL 8 on a port you choose, with your schema and seed data loaded.
- **Snapshots and rollback.** Archive the database before a risky migration, then restore it in one step if it goes wrong. The old snapshots stay on disk.
- **Repeatable export.** Pull schema and data from a source server with a read-only account. The schema dump is rewritten to your local database name so it loads straight in.
- **No secrets in the repo.** Config lives in a gitignored `.env`, and the export password is prompted for, never stored.

---

## Requirements

- Docker
- Bash (already there on macOS and Linux; on Windows use Git Bash or WSL, not `cmd.exe`)

---

## Quick start

```bash
cp .env.example .env          # adjust the port / names if you like

./scripts/up.sh               # start MySQL 8 in Docker
./scripts/load.sh             # create the DB and load schema + demo seed data
./scripts/cli.sh              # open a mysql shell and look around
```

That's a working database with two schools, a handful of users, courses, and enrolments, all wired together with foreign keys. Connect an app to it at `localhost:3307` (or whatever `HOST_PORT` you set).

---

## The scripts

| Script | What it does |
|---|---|
| `up.sh [--fresh]` | Start the container. `--fresh` wipes the data dir and initialises an empty database first. |
| `down.sh` | Stop and remove the container. The data dir is kept, so `up.sh` brings the same database back. |
| `load.sh` | Create the database and apply `schema/*.sql` then `seed/*.sql`, in filename order. |
| `cli.sh` | Open an interactive `mysql` shell in the container. |
| `export.sh [schema\|data\|all]` | Dump schema and/or data from the source server in `.env` into `./dumps`. |
| `snapshot.sh` | Archive the data directory into `./snapshots/snapshot-<timestamp>.tar.gz`. |
| `restore.sh [file]` | Restore a snapshot over the current data directory (pick from a list, or pass a path). |

---

## Using your own database

The `schema/` and `seed/` folders hold plain `.sql` files that are applied in numeric order. To use a real database instead of the demo:

1. Put your source connection details in `.env` (`SRC_HOST`, `SRC_PORT`, `SRC_USER`, `SRC_DB`). Use a read-only account.
2. Pull it down:
   ```bash
   ./scripts/export.sh all      # writes dumps/schema-<date>.sql and dumps/data-<date>.sql
   ```
3. Either load those dumps directly, or drop your own files into `schema/` and `seed/` (numbered, so they load in the right order) and run `./scripts/load.sh`.

Seed files build the dataset in dependency order: schools first, then the users who belong to them, then courses, then enrolments. Keep new seeds numbered so a foreign key never points at a row that hasn't been inserted yet.

---

## Snapshots

Snapshots capture the whole data directory, so they include every table and its exact state, not just the demo tables.

```bash
./scripts/snapshot.sh     # before a migration you're not sure about
# ... run the migration, poke at it ...
./scripts/restore.sh      # pick the snapshot to go back to
```

The container is stopped while the files are archived so the copy is consistent, then restarted.

---

## Configuration

Everything is set in `.env` (copied from `.env.example`):

| Variable | Meaning |
|---|---|
| `CONTAINER_NAME` | Docker container name |
| `MYSQL_IMAGE` | MySQL image tag (default `mysql:8.0`) |
| `MYSQL_ROOT_PASSWORD` | root password for the local container |
| `MYSQL_DATABASE` | database name to create and load into |
| `HOST_PORT` | host port mapped to MySQL's 3306 |
| `SRC_HOST` / `SRC_PORT` / `SRC_USER` / `SRC_DB` | source server for `export.sh` |

`config/my.cnf` sets a strict `sql_mode` and `lower_case_table_names`. That last one can only be set when the data directory is first created, so if you change it, start fresh with `./scripts/up.sh --fresh`.

---

## Notes

- Make the scripts executable after cloning: `chmod +x scripts/*.sh`
- The data directory is bind-mounted from `./data`. If you hit permission or performance issues with bind mounts on macOS or Windows, switch `up.sh` to a named Docker volume.
- `data/`, `snapshots/`, `dumps/` and `.env` are all gitignored.

## License

MIT, see [LICENSE](LICENSE).
