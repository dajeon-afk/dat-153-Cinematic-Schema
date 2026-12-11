BEGIN;

-- Remove tables not supported by the selected IMDb datasets.
-- Drop the relationship table before its referenced studio table.
DROP TABLE IF EXISTS public.movie_studios;
DROP TABLE IF EXISTS public.studios;
DROP TABLE IF EXISTS public.reviews;

COMMIT;
