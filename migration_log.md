# Migration Log

A running record of every schema change made to the live Supabase database after the initial deployment. Add a new entry each time you create a migration, newest at the bottom.

## 2026-11-20: Add vw_top_rated_movies_by_genre view

- **Migration file:** `supabase/migrations/20261120194713 _create_vw_top_rated_movies_by_genre.sql`
- **What changed:** Created the view `vw_top_rated_movies_by_genre`, which joins `movies`, `movie_genres`, `genres`, and `ratings`. It returns each movie's title, genre, release date, rating source, and rating value. 
- **Why:** Analysts looking for highly rated movies in a genre would otherwise have to write the same four-table join every time. The view puts that join in one place.
 **Verification:** Pushed to TEST, then PROD.

<<<<<<< HEAD
## 2026-11-05: Add metadata columns and modified_at triggers
- **Migration file:** `supabase/migrations/20261105150057_add_metadata_columns.sql`
- **What changed:** Added `created_at` and `modified_at` (TIMESTAMPTZ, NOT NULL, default `now()`) to all 10 tables in `public`: genres, movie_cast, movie_crew, movie_genres, movie_studios, movies, people, ratings, reviews, studios. Created one shared trigger function, `fn_set_modified_at()`, which sets `modified_at` to `now()`. Attached a `tr_<table>_set_modified_at` BEFORE UPDATE trigger to each table, 10 in total.
- **Why:** Every production table now shows when the row was first created and changed. 
- **Verification:** Pushed to TEST. The assignment's checker query returned 0 rows, so every table has both columns. A test row inserted into `genres` and then updated kept the same `created_at`, and `modified_at` advanced. The test row was deleted afterward. 

## 2026-11-20: Add vw_top_rated_movies_by_genre view
- **Migration file:** `supabase/migrations/20261120194713 _create_vw_top_rated_movies_by_genre.sql`
- **What changed:** Created the view `vw_top_rated_movies_by_genre`, which joins `movies`, `movie_genres`, `genres`, and `ratings`. It returns each movie's title, genre, release date, rating source, and rating value. 
- **Why:** Analysts looking for highly rated movies in a genre would otherwise have to write the same four-table join every time. The view puts that join in one place. Each row is one [FILL IN: e.g., "rating of a movie within one of its genres"].
- **Verification:** Pushed to TEST, then PROD. [FILL IN: the test query you ran and the row count returned on TEST and PROD.]

## 2026-11-20: Add fn_runtime_hours function
=======
## 2026-11-20: Add fn_runtime_hours function

>>>>>>> d4f35b3 (updated migration_log.md)
- **Migration file:** `supabase/migrations/20261120193631_create_fn_runtime_hours.sql`
- **What changed:** Created `fn_runtime_hours(integer)`, which takes a movie's runtime in minutes and returns the equivalent duration in hours.
- **Why:** Gives analysts a reusable minutes-to-hours conversion, so nobody has to do the arithmetic by hand and the result stays consistent wherever it is used.
- **Verification:** Pushed to TEST, then PROD. `SELECT fn_runtime_hours(135);`

## 2026-11-21: Add indexes on movies, people, and movie_genres
<<<<<<< HEAD
=======

>>>>>>> d4f35b3 (updated migration_log.md)
- **Migration file:** `supabase/migrations/20261120152911_create_indexes.sql`
- **What changed:** Created four indexes with `CREATE INDEX IF NOT EXISTS`: `ix_movie_genres_movie_id` on `movie_genres(movie_id)`, `ix_movies_title` on `movies(title)`, `ix_movies_release_date` on `movies(release_date)`, and `ix_people_name` on `people(name)`.
- **Why:** `ix_movie_genres_movie_id` covers the foreign key that `vw_top_rated_movies_by_genre` joins on, which PostgreSQL does not index automatically. `ix_movies_title` supports movie-title lookups, `ix_movies_release_date` supports date filters and range queries, and `ix_people_name` supports searches for actors, directors, and other people by name. Without an index, PostgreSQL has to scan the whole table for each of these.
- **Verification:** Pushed to TEST, then PROD. Ran `EXPLAIN (ANALYZE, BUFFERS)` on TEST before and after the migration.
