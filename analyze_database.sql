


-- Q1: What are the 10 longest movies in the database?
-- Techniques: SELECT, FROM, WHERE, ORDER BY

SELECT
    title,
    release_date,
    runtime
FROM public.movies
WHERE runtime IS NOT NULL
ORDER BY runtime DESC, movie_id
LIMIT 10;


-- Q2: What are the 10 highest-rated movies?
-- Techniques: INNER JOIN, WHERE, ORDER BY

SELECT
    m.title,
    m.release_date,
    r.rating_value,
    r.rating_source
FROM public.movies AS m
INNER JOIN public.ratings AS r
    ON m.movie_id = r.movie_id
WHERE r.rating_value IS NOT NULL
ORDER BY r.rating_value DESC, m.movie_id
LIMIT 10;


-- Q3: Which movies do not have ratings?
-- Techniques: LEFT JOIN, WHERE, ORDER BY

SELECT
    m.movie_id,
    m.title,
    m.release_date
FROM public.movies AS m
LEFT JOIN public.ratings AS r
    ON m.movie_id = r.movie_id
WHERE r.movie_id IS NULL
ORDER BY m.title, m.movie_id
LIMIT 20;


-- Q4: Which people have worked as both cast and crew members?
-- Techniques: INTERSECT, INNER JOIN, CTE

WITH cast_and_crew AS (
    SELECT person_id
    FROM public.movie_cast

    INTERSECT

    SELECT person_id
    FROM public.movie_crew
)
SELECT
    p.person_id,
    p.name
FROM public.people AS p
INNER JOIN cast_and_crew AS c
    ON p.person_id = c.person_id
ORDER BY p.name, p.person_id
LIMIT 20;


-- Q5: Which genres have the highest average ratings,
-- considering genres with at least 100 rated movies?
-- Techniques: INNER JOIN, GROUP BY, HAVING, ORDER BY

SELECT
    g.genre_name,
    COUNT(DISTINCT mg.movie_id) AS movie_count,
    ROUND(AVG(r.rating_value)::numeric, 2) AS average_rating
FROM public.genres AS g
INNER JOIN public.movie_genres AS mg
    ON g.genre_id = mg.genre_id
INNER JOIN public.ratings AS r
    ON mg.movie_id = r.movie_id
WHERE r.rating_value IS NOT NULL
GROUP BY g.genre_id, g.genre_name
HAVING COUNT(DISTINCT mg.movie_id) >= 100
ORDER BY average_rating DESC, g.genre_name;


-- Q6: What are the five highest-rated movies within each genre?
-- Techniques: CTE, window function (ROW_NUMBER OVER PARTITION BY),
-- custom view

WITH ranked_movies AS (
    SELECT
        genre_name,
        movie_id,
        title,
        rating_value,
        ROW_NUMBER() OVER (
            PARTITION BY genre_name
            ORDER BY rating_value DESC, movie_id
        ) AS genre_rank
    FROM public.vw_top_rated_movies_by_genre
    WHERE rating_value IS NOT NULL
)
SELECT
    genre_name,
    title,
    rating_value,
    genre_rank
FROM ranked_movies
WHERE genre_rank <= 5
ORDER BY genre_name, genre_rank;


-- Q7: Which movies have ratings above the overall average?
-- Techniques: Subquery, INNER JOIN, WHERE, ORDER BY

SELECT
    m.title,
    m.release_date,
    r.rating_value
FROM public.movies AS m
INNER JOIN public.ratings AS r
    ON m.movie_id = r.movie_id
WHERE r.rating_value > (
    SELECT AVG(rating_value)
    FROM public.ratings
)
ORDER BY r.rating_value DESC, m.movie_id
LIMIT 20;


-- Q8: Which cast members have appeared in the most movies?
-- Techniques: CTE, GROUP BY, INNER JOIN, ORDER BY

WITH cast_movie_counts AS (
    SELECT
        person_id,
        COUNT(DISTINCT movie_id) AS movie_count
    FROM public.movie_cast
    GROUP BY person_id
)
SELECT
    p.name,
    c.movie_count
FROM cast_movie_counts AS c
INNER JOIN public.people AS p
    ON c.person_id = p.person_id
ORDER BY c.movie_count DESC, p.person_id
LIMIT 10;


-- Q9: What are the 10 highest-rated drama movies?
-- Techniques: Custom view, SELECT, WHERE, ORDER BY

SELECT
    title,
    release_date,
    rating_source,
    rating_value
FROM public.vw_top_rated_movies_by_genre
WHERE genre_name = 'Drama'
    AND rating_value IS NOT NULL
ORDER BY rating_value DESC, movie_id
LIMIT 10;


-- Q10: What is the average movie runtime in hours for each genre?
-- Techniques: Custom function, INNER JOIN, GROUP BY, ORDER BY

SELECT
    g.genre_name,
    COUNT(DISTINCT m.movie_id) AS movie_count,
    ROUND(
        AVG(public.fn_runtime_hours(m.runtime))::numeric,
        2
    ) AS average_runtime_hours
FROM public.movies AS m
INNER JOIN public.movie_genres AS mg
    ON m.movie_id = mg.movie_id
INNER JOIN public.genres AS g
    ON mg.genre_id = g.genre_id
WHERE m.runtime IS NOT NULL
    AND m.runtime > 0
GROUP BY g.genre_id, g.genre_name
ORDER BY average_runtime_hours DESC, g.genre_name;