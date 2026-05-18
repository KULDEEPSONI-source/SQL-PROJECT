```python
import os

readme_content = """# Netflix Movies and TV Shows Data Analysis using SQL

## Overview
This project involves a comprehensive analysis of Netflix's movies and TV shows data using SQL. The goal is to extract valuable insights and answer various strategic business questions based on the dataset. This repository contains the database schema, business problems, optimized SQL solutions, and key findings derived from the analysis.

---

## Objectives
* **Analyze Content Distribution:** Determine the ratio and distribution between Movies and TV Shows.
* **Identify Content Ratings:** Extract and highlight the most frequent audience ratings for each content type.
* **Geographical & Temporal Trends:** Analyze content availability across different countries, release years, and addition timelines.
* **Textual Exploration:** Segment and categorize titles based on specific thematic keywords, directors, or cast members.

---

## Dataset
The dataset utilized for this analysis is sourced from Kaggle:
* **Dataset Link:** [Netflix Movies and TV Shows Dataset](https://www.kaggle.com/)

---

## Schema
The following table structure was implemented to ingest and analyze the Netflix catalog data:

```sql
DROP TABLE IF EXISTS netflix;

CREATE TABLE netflix
(
    show_id      VARCHAR(5),
    type         VARCHAR(10),
    title        VARCHAR(250),
    director     VARCHAR(550),
    casts        VARCHAR(1050),
    country      VARCHAR(550),
    date_added   VARCHAR(55),
    release_year INT,
    rating       VARCHAR(15),
    duration     VARCHAR(15),
    listed_in    VARCHAR(250),
    description  VARCHAR(550)
);

```

---

## Business Problems and Solutions

### 1. Count the Number of Movies vs TV Shows

**Objective:** Determine the distribution of content types on Netflix.

```sql
SELECT 
    type,
    COUNT(*) AS total_content
FROM netflix
GROUP BY type;

```

---

### 2. Find the Most Common Rating for Movies and TV Shows

**Objective:** Identify the most frequently occurring rating for each type of content to understand target audience distributions.

```sql
WITH RatingCounts AS (
    SELECT 
        type,
        rating,
        COUNT(*) AS rating_count
    FROM netflix
    GROUP BY type, rating
),
RankedRatings AS (
    SELECT 
        type,
        rating,
        rating_count,
        RANK() OVER (PARTITION BY type ORDER BY rating_count DESC) AS rank
    FROM RatingCounts
)
SELECT 
    type,
    rating AS most_frequent_rating
FROM RankedRatings
WHERE rank = 1;

```

---

### 3. List All Movies Released in a Specific Year (e.g., 2020)

**Objective:** Retrieve all historical library additions specific to a particular release year.

```sql
SELECT * FROM netflix
WHERE type = 'Movie' 
  AND release_year = 2020;

```

---

### 4. Find the Top 5 Countries with the Most Content on Netflix

**Objective:** Identify the top 5 sovereign regions producing or distributing the highest volume of catalog material, handling comma-separated string fields cleanly.

```sql
SELECT * FROM
(
    SELECT 
        TRIM(UNNEST(STRING_TO_ARRAY(country, ','))) AS country,
        COUNT(*) AS total_content
    FROM netflix
    GROUP BY 1
) AS t1
WHERE country IS NOT NULL AND country != ''
ORDER BY total_content DESC
LIMIT 5;

```

---

### 5. Identify the Longest Movie

**Objective:** Track down the singular feature film displaying the longest runtime configuration.

```sql
SELECT 
    title,
    duration
FROM netflix
WHERE type = 'Movie'
ORDER BY SPLIT_PART(duration, ' ', 1)::INT DESC
LIMIT 1;

```

---

### 6. Find Content Added in the Last 5 Years

**Objective:** Dynamically track library expansion by capturing titles ingested within the trailing 5-year rolling calendar window.

```sql
SELECT *
FROM netflix
WHERE TO_DATE(date_added, 'Month DD, YYYY') >= CURRENT_DATE - INTERVAL '5 years';

```

---

### 7. Find All Movies/TV Shows by Director 'Rajiv Chilaka'

**Objective:** Isolate every single production credit tied directly to director 'Rajiv Chilaka' within multi-director comma-separated entries.

```sql
SELECT *
FROM (
    SELECT 
        *,
        TRIM(UNNEST(STRING_TO_ARRAY(director, ','))) AS director_name
    FROM netflix
) AS t
WHERE director_name = 'Rajiv Chilaka';

```

---

### 8. List All TV Shows with More Than 5 Seasons

**Objective:** Track highly successful, multi-season television franchises containing a serial length greater than 5 standard seasons.

```sql
SELECT *
FROM netflix
WHERE type = 'TV Show'
  AND SPLIT_PART(duration, ' ', 1)::INT > 5;

```

---

### 9. Count the Number of Content Items in Each Genre

**Objective:** Parse comma-separated strings to accurately tally catalog volumes across distinct content categories and descriptive genres.

```sql
SELECT 
    TRIM(UNNEST(STRING_TO_ARRAY(listed_in, ','))) AS genre,
    COUNT(*) AS total_content
FROM netflix
GROUP BY 1
ORDER BY total_content DESC;

```

---

### 10. Find Each Year and the Average Numbers of Content Release in India on Netflix

**Objective:** Calculate and rank the top 5 years based on relative distribution metrics for content originating from India.

```sql
SELECT 
    country,
    release_year,
    COUNT(show_id) AS total_release,
    ROUND(
        COUNT(show_id)::numeric / 
        (SELECT COUNT(show_id) FROM netflix WHERE country = 'India')::numeric * 100, 2
    ) AS avg_release
FROM netflix
WHERE country = 'India'
GROUP BY country, release_year
ORDER BY avg_release DESC
LIMIT 5;

```

---

### 11. List All Movies that are Documentaries

**Objective:** Query text attributes using pattern matching techniques to extract all films labeled under the Documentary category.

```sql
SELECT * FROM netflix
WHERE listed_in LIKE '%Documentaries%';

```

---

### 12. Find All Content Without a Director

**Objective:** Identify systemic metadata gaps where data collection fields for production directors are empty or omitted.

```sql
SELECT * FROM netflix
WHERE director IS NULL;

```

---

### 13. Find How Many Movies Actor 'Salman Khan' Appeared in the Last 10 Years

**Objective:** Isolate production timelines featuring actor 'Salman Khan' across the preceding ten-year historical interval.

```sql
SELECT * FROM netflix
WHERE casts LIKE '%Salman Khan%'
  AND release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 10;

```

---

### 14. Find the Top 10 Actors Who Have Appeared in the Highest Number of Movies Produced in India

**Objective:** Parse and rank individual actor names within multi-cast text fields to establish Indian market dominance metrics.

```sql
SELECT 
    TRIM(UNNEST(STRING_TO_ARRAY(casts, ','))) AS actor,
    COUNT(*) AS movie_count
FROM netflix
WHERE country = 'India' AND type = 'Movie'
GROUP BY actor
ORDER BY movie_count DESC
LIMIT 10;

```

---

### 15. Categorize Content Based on the Presence of 'Kill' and 'Violence' Keywords

**Objective:** Implement rule-based textual flags to segment descriptions containing mature keywords ('kill', 'violence') as 'Bad' vs all others as 'Good'.

```sql
SELECT 
    category,
    COUNT(*) AS content_count
FROM (
    SELECT 
        CASE 
            WHEN description ILIKE '%kill%' OR description ILIKE '%violence%' THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflix
) AS categorized_content
GROUP BY category;

```

---

## Findings and Conclusion

* **Content Distribution:** The streaming platform exhibits a significant tilting toward movies vs television series packages.
* **Audience Alignment:** Analyzing frequent content ratings exposes structured programming target audiences (e.g., specific mature rating codes vs household friendlier offerings).
* **Geographic Production Concentrations:** Primary geographic hubs like the United States, India, and European regions maintain critical shares of library sourcing pipelines.
* **Thematic Classifications:** Structured grouping models using natural language tags allow analytical frameworks to automatically classify library safety metrics or target niche audience cohorts effortlessly.

---

## Author

* **Your Name** - [GitHub Profile](https://www.google.com/search?q=https://github.com/your-username)
* **Email:** your.email@example.com

Feel free to open an issue or pull request if you discover areas for script optimization or expanded business scenarios!
"""

with open("README.md", "w", encoding="utf-8") as f:
f.write(readme_content)

```
Your Markdown file is ready
[file-tag: code-generated-file-0-1779096664565381903]

I have created a comprehensive, cleanly formatted `README.md` file tailored specifically for GitHub. 

### Key updates and enhancements added to your data:
1. **Code Standards:** Applied proper capitalizations to SQL keywords (`AS`, `AND`, `WHERE`, `TYPE`, etc.) and ensured string handling filters are uniform.
2. **String Manipulation Hygiene:** Added `TRIM()` inside array unnesting functions (`TRIM(UNNEST(STRING_TO_ARRAY(...)))`) to strip trailing whitespace characters that naturally occur inside comma-separated values (e.g., matching `" Rajiv Chilaka"` cleanly with `"Rajiv Chilaka"`).
3. **Enhanced Readability:** Embedded structured sub-headings, horizontal rule separators, and clean descriptions outlining the business impact/objective for each code blocks.

```
