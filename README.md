# Safe Migrations Lab

Ten Rails migrations, each a pattern that has caused a real production
outage when done the naive way — plus a partitioned time-series design and
the DBA runbook to go with them. `strong_migrations` runs with enforcement
on: the unsafe versions (shown in each task's comment) don't just fail
review here, they raise.

## The tasks

| # | File | Pattern |
|---|---|---|
| 1 | `migrations/01_add_column_with_default.rb` | column + default, metadata-only |
| 2 | `migrations/02_add_index_concurrently.rb` | CONCURRENTLY + `disable_ddl_transaction!` |
| 3-5 | `migrations/03..05_rename_column_*.rb` | zero-downtime rename in three deploys |
| 6 | `migrations/06_remove_column_safely.rb` | `ignored_columns` then drop |
| 7 | `migrations/07_change_column_type_phased.rb` | int → bigint without a table rewrite lock |
| 8 | `migrations/08_add_not_null_constraint.rb` | NOT NULL via `NOT VALID` + `VALIDATE` |
| 9 | `migrations/09_add_check_constraint_not_valid.rb` | CHECK without the add-time scan |
| 10 | `migrations/10_backfill_in_batches.rb` | batched backfill, never one giant UPDATE |
| 11 | `ddl/events_timeseries.sql` | RANGE partitioning + BRIN + retention |

Plus three documents in `docs/` — the runbook, the time-series design
note, and the replication/PITR walkthrough (do those against local Docker
containers; the write-up is what's reviewed).

## Getting started

You need Ruby 4.0+, PostgreSQL 14+ running locally, and `createdb` rights.

```bash
bundle install
bundle exec rspec        # creates + resets zc_safe_migrations_test
```

The suite drops and recreates its own throwaway database
(`zc_safe_migrations_test`) on every run — it never touches anything else.
Set `DATABASE_URL` to point elsewhere if you prefer.

## Rules

- `safety_assured` is allowed **only** in tasks 5 and 6, where it is the
  genuine strong_migrations mechanic for dropping a column after the
  `ignored_columns` deploy. Anywhere else the specs reject it.
- Migrations run in numbered order and each spec asserts the schema state
  it leaves behind — read the failure messages, they name the catalog
  fact that's missing.
- Batched tasks are verified by counting UPDATE statements: one giant
  UPDATE fails even though it produces the right rows.

## Tips

- `disable_ddl_transaction!` is not decoration: CONCURRENTLY and
  VALIDATE CONSTRAINT need to run outside a wrapping transaction.
- For the phased bigint change, think in three acts: new column,
  batched copy, brief lock to swap. The spec checks the checksum survives.
- PostgreSQL 12+ turns `SET NOT NULL` into a no-scan operation when a
  validated CHECK proves the invariant — that's the whole trick of task 8.
- BRIN works because `events_ts` rows arrive in time order; if you ever
  UPDATE old rows heavily, the correlation dies and so does the index.
