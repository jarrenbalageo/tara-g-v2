# PostgreSQL backups

Production PostgreSQL (identity, catalog, check-ins, and related data) must be recoverable without relying on a single host disk.

## Schedule and retention

- **Daily automated backups** of the primary PostgreSQL database.
- **Retention: 7–30 days** (operator chooses the window within that range; document the chosen value in deployment config).
- Backups must be stored **off the database VM** (object storage or separate volume).

## Restore verification

- Run a **monthly restore test**: restore a recent backup into an isolated database, run basic sanity checks (connect, count core tables, optional migration version), then tear down.
- Log the test date and outcome; failed tests block treating backups as valid until fixed.

## Local restore check (developer)

Use this on a machine with Homebrew PostgreSQL 18 client tools and a local `tarag` database to verify dump/restore mechanics:

```bash
export PATH="/opt/homebrew/opt/postgresql@18/bin:$PATH"
pg_dump -d tarag -Fc -f /tmp/tarag.dump
createdb tarag_restore_check
pg_restore -d tarag_restore_check /tmp/tarag.dump
dropdb tarag_restore_check
```

Production backup automation and cron are **not required in Platform foundation**; this slice only requires the written rules above.