-- --Netflix Project-- 
CREATE DATABASE IF NOT EXISTS NETFLIX_DB;
USE NETFLIX_DB;
-- DROP TABLE IF EXISTS NETFLIX;
CREATE TABLE IF  NOT EXISTS NETFLIX(
show_id	VARCHAR(6),
type VARCHAR(10),
title VARCHAR(150),
director VARCHAR(208),
casts VARCHAR(1000),
country VARCHAR(150),
date_added VARCHAR(50),
release_year INT,
rating VARCHAR(10),
duration VARCHAR(15),
listed_in VARCHAR(155),
description	VARCHAR(250)
);
SELECT COUNT(*) AS total_content FROM NETFLIX;
SELECT DISTINCT type FROM NETFLIX;
SELECT * FROM  NETFLIX;

-- 1.Count the number of Movies vs tv shows
SELECT COUNT(type), type FROM  NETFLIX GROUP BY type;
-- 2. find most common rating for movies and TV shows
SELECT type,rating,COUNT(*), RANK() OVER(PARTITION BY type ORDER BY COUNT(*) DESC) AS ranking FROM NETFLIX
GROUP BY 1,2 ORDER BY 1,3 DESC;
-- 3.list all movies released in specific year(eg.,2020)
SELECT * FROM NETFLIX WHERE type ='MOVIE' AND release_year = 2020;
-- 4.Find the top 5 countries with the most content on netflix.
SELECT UNNEST(STRING_TO_ARRAY(country,',')) as new_country,COUNT(show_id) as total_content
FROM NETFLIX GROUP BY country ORDER BY 2 DESC LIMIT 5;
-- 5 IDENTIFY THE LONGEST MOVIE ?
SELECT * FROM NETFLIX WHERE type = 'Movie' AND duration=(SELECT MAX(duration) FROM NETFLIX);
-- 6.FIND THE CONTENT ADDED IN THE LAST 5 YEARS?
-- SELECT * FROM NETFLIX WHERE TO_DATE(date_added, 'Month DD, YYYY') = current_date()- interval'5 YEARS'
-- 7. FIND ALL THE TV\MOVIE SHOWS BY DIRECTOR 'RAJIV CHILAKA':
SELECT * FROM NETFLIX WHERE director LIKE '%Julien Leclercq%';

-- 8 list all tv shows more than 5 sessions
SELECT *
FROM NETFLIX
WHERE 
type = 'TV Show' 
  AND SPLIT_PART(duration, ' ', 1)::numeric > 5;

-- 9.Count the number of content items in each genre

SELECT
UNNEST(STRING_TO_ARRAY(listed_in,',')) AS genre,
COUNT(show_id)
FROM NETFLIX GROUP BY genre

-- 10.Find each year and the average number of content release by INDIA on netflix.
-- return top5 year with highest avg content release!

SELECT EXTRACT(YEAR FROM TO_DATE(date_added,'Month DD, YYYY')) as yrs,COUNT(*),COUNT(*)::numeric/(SELECT COUNT(*) FROM NETFLIX WHERE country = 'India')::numeric*100
FROM NETFLIX WHERE country = 'India'GROUP BY 1

-- 11.list all movies that are documentaries

SELECT * FROM NETFLIX 
WHERE listed_in LIKE '%documentaries%'

-- 12. Find all content without a director

SELECT * FROM NETFLIX 
WHERE director IS NULL;

-- 13.FIND HOW MANY MOVIES ACTOR 'SALMAN KHAN' APPEARED IN LAST 10 YEARS!
SELECT * FROM NETFLIX
WHERE 
casts LIKE '%Salman Khan%'
AND release_year> EXTRACT(YEAR FROM CURRENT_DATE) - 10;

-- 14. FIND THE TOP 10 ACTOR WHO HAVE APPEARED IN THE HIGHEST NUMBER OF MOVIES PRODUCED IN INDIA.
SELECT
 -- show_id,
--  cast
UNNEST(STRING_TO_ARRAY(casts,',')),
COUNT(*) AS total_content
FROM NETFLIX 
where country LIKE '%india'
GROUP BY 1 order by 2 desc limit 5;


-- 15. Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
-- the description field. Label content containing these keywords as 'Bad' and all other 
-- content as 'Good'. Count how many items fall into each category.
WITH new_cat AS(
SELECT *,
CASE 
WHEN description LIKE '%kills%' OR 
description LIKE '%violence%' THEN 'BAD '
ELSE 'GOOD'
END CATEGORY
FROM NETFLIX
)
SELECT 
category,count(*) as total_content
FROM  new_cat
GROUP BY 1
