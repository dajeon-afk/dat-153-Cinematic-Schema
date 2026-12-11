BEGIN;

ALTER TABLE public.movies
ADD COLUMN IF NOT EXISTS release_year INTEGER;

DROP VIEW public.vw_top_rated_movies_by_genre;

ALTER TABLE public.movies
DROP COLUMN release_date;

CREATE VIEW public.vw_top_rated_movies_by_genre
WITH (security_invoker = true)
AS
SELECT
    g.genre_name,
    m.movie_id,
    m.title,
    m.release_year,
    r.rating_source,
    r.rating_value
FROM public.movies AS m
JOIN public.movie_genres AS mg
    ON m.movie_id = mg.movie_id
JOIN public.genres AS g
    ON mg.genre_id = g.genre_id
JOIN public.ratings AS r
    ON m.movie_id = r.movie_id;

CREATE INDEX IF NOT EXISTS ix_movies_release_year
ON public.movies (release_year);

COMMIT;