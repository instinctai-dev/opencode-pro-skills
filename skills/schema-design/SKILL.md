---
name: schema-design
description: Use when designing a database schema or changing one - tables, keys, indexes, timestamps, soft deletes, migrations - on Postgres/Supabase or any SQL store. Covers the constraints that stop bad rows and the migration order that does not break the running app.
---

# Schema design

Design for the questions the app actually asks, and let the database refuse bad rows. Every constraint you skip becomes a bug in code later.

## Start from the questions

Write the five questions the app must answer, in order of importance. The schema follows from them, not from the screens. Then the three queries that will run most often, and their plan. A schema that cannot answer the main question without a join across five tables is the wrong schema.

## Tables

- One entity per table. Plural names in SQL, the same everywhere.
- `id uuid primary key default gen_random_uuid()` or `bigint generated always as identity`. Never a natural key as the primary key: emails and usernames change.
- `created_at timestamptz not null default now()`, `updated_at timestamptz` with a trigger. `timestamptz`, never `timestamp`: the second one loses the timezone and you find out in production.
- Money as integer minor units or `numeric(12,2)`. Never float.
- `text`, not `varchar(255)`, unless the limit is a real rule. If it is a rule, a check constraint enforces it.
- Enums: a check constraint or a lookup table, not a Postgres enum you can never remove a value from.

## Relationships

- Foreign keys always, with the delete behaviour you mean: `on delete cascade` for rows the parent owns, `restrict` for references you must not lose, `set null` for optional links.
- Many to many: a join table with a composite primary key, its own timestamps, and no surrogate id unless something references the link itself.
- An ownership column (`user_id`, `org_id`) on every row a user can own. Indexed. Used in the RLS policy. This one column is the difference between a safe multi-tenant app and a breach.

## Constraints are the cheapest bug fix

```sql
not null
unique (lower(email))
check (price_minor >= 0)
check (status in ('draft','paid','shipped','cancelled'))
check (ends_at > starts_at)
unique (user_id, day)          -- one row per user per day, enforced
```

Also consider `exclude using gist` for overlapping ranges, and a partial unique index for "only one active row per user".

## Indexes

- Every foreign key, and every column in a hot `where` or `order by`.
- Composite in selectivity order: the column you filter on equality first, then the range.
- Partial for the common filter: `create index on orders (user_id) where deleted_at is null;`
- Look before adding more:
  ```sql
  explain analyze select ...;
  ```
  A seq scan on a table under a few thousand rows is fine. A seq scan on a growing table is the bug.

## Soft delete

Use `deleted_at timestamptz` when the user needs undo or history; otherwise delete the row. If you soft delete, then every query, every unique constraint and every RLS policy needs the filter, and the day someone forgets one, deleted data reappears. Say that cost out loud before choosing it.

## Migrations

- One change per migration. Forward only in production, with a down only if you will actually run it.
- Additive first: add the nullable column, backfill in batches, then set `not null`.
- Never rename in one step: add the new, dual-write, backfill, switch reads, then drop the old.
- Test on a copy with real-sized data, not the empty dev database. The lock a migration takes on a big table is the outage.
- Supabase: SQL in `supabase/migrations/`, RLS in the same migration as the table. Load `supabase-rls`.

## Write it down before the code

The questions, the tables, the indexes, the three queries with their plan, and the one row you cannot represent. Build after that, not before.
