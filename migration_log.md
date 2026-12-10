# Migration Log

A running record of schema changes made to the Cinematic Schema database after its initial deployment. Each entry documents the migration, its purpose, and verification.

## 2026-11-05: Add metadata columns and modified_at triggers

- **Migration file:** `supabase/migrations/20261105150057_add_metadata_columns.sql`
- **What changed:** Added `created_at` and `modified_at` columns with the `TIMESTAMPTZ` data type, `NOT NULL` constraints, and default timestamps. Created a shared trigger function, `fn_set_modified_at()`, and attached `BEFORE UPDATE` triggers to automatically update the `modified_at` column.
- **Why:** These metadata columns allow users to track when records were created and last modified without manually updating timestamps.
- **Verification:** Tested by inserting and updating a record in the `genres` table. The `created_at` value remained unchanged while the `modified_at` value advanced. The test record was subsequently deleted.
- **Schema evolution:** The original migration covered ten tables. The final database design contains seven tables following the removal of `studios`, `movie_studios`, and `reviews`.

## 2026-11-20: Add top-rated movies by genre view

- **Migration file:** `supabase/migrations/20261120152911_add_top_rated_movies_by_genre_view.sql`
- **What changed:** Created `vw_top_rated_movies_by_genre`, which joins `movies`, `movie_genres`, `genres`, and `ratings`. Each row represents a movie's rating within one of its associated genres.
- **Why:** The view simplifies analytical queries by allowing users to retrieve movie ratings by genre without repeatedly writing the same four-table join.
- **Verification:** Deployed to TEST and PROD. The view can be validated by querying its results and comparing them against the underlying tables.

## 2026-11-20: Add runtime hours function

- **Migration file:** `supabase/migrations/20261120193631_add_runtime_hours_function.sql`
- **What changed:** Created `fn_runtime_hours(integer)`, which converts movie runtimes from minutes to hours.
- **Why:** Provides a reusable and consistent conversion function for analytical queries involving movie durations.
- **Verification:** Tested using `SELECT fn_runtime_hours(135);`. The expected result is 2.25 hours.

## 2026-11-20: Add search indexes

- **Migration file:** `supabase/migrations/20261120194713_add_search_indexes.sql`
- **What changed:** Created three indexes:
  - `ix_movies_title` on `movies(title)`
  - `ix_movies_release_date` on `movies(release_date)`
  - `ix_people_name` on `people(name)`
- **Why:** These indexes improve the efficiency of movie-title searches, release-date filtering, and searches for actors, directors, and other people by name.
- **Verification:** Query execution plans can be evaluated usinggrep -nE '^(<<<<<<<|=======|>>>>>>>)' migration_log.md