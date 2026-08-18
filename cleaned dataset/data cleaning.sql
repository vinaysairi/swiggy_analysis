SELECT * FROM swiggy_analyse.swiggy;

CREATE TABLE swiggy_staging like swiggy_analyse.swiggy;

INSERT swiggy_analyse.swiggy_staging
SELECT * FROM swiggy_analyse.swiggy;

SELECT count(*) FROM swiggy_analyse.swiggy;

SELECT distinct(rating)
FROM swiggy_analyse.swiggy_staging;

SELECT distinct(name)
FROM swiggy_analyse.swiggy_staging;

-- Check for nulls in key columns
SELECT
  SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS null_names,
  SUM(CASE WHEN rating IS NULL THEN 1 ELSE 0 END) AS null_ratings,
  SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_cities
FROM swiggy_analyse.swiggy_staging;

-- Remove rows where rating is 'NEW' or '--' (not yet rated)
DELETE FROM swiggy_analyse.swiggy_staging
WHERE rating = 'NEW' OR rating = '--';

select count(*) from swiggy_staging;

select * from swiggy_staging;

select id, name, 
row_number() over (partition by id, name order by id asc) 
from swiggy_analyse.swiggy_staging;

with ranked_CTE AS(
select *,
row_number() over (partition by id,name,city,rating,rating_count,lic_no,link,address,menu order by id asc) AS rn
from swiggy_analyse.swiggy_staging
)
SELECT * 
FROM ranked_CTE
where rn > 1;

CREATE TABLE `swiggy_staging2` (
  `id` int DEFAULT NULL,
  `name` text,
  `city` text,
  `rating` text,
  `rating_count` text,
  `cost` text,
  `cuisine` text,
  `lic_no` bigint DEFAULT NULL,
  `link` text,
  `address` text,
  `menu` text,
  `rn` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * from swiggy_staging2;


INSERT INTO swiggy_staging2
select *,
row_number() over (partition by id,name,city,rating,rating_count,lic_no,link,address,menu order by id asc) AS rn
from swiggy_analyse.swiggy_staging;

SELECT * FROM swiggy_staging2;

DELETE 
FROM swiggy_staging2
WHERE RN > 1;

-- Remove rows where rating is 'NEW' or '--' (not yet rated)
DELETE FROM swiggy_analyse.swiggy_staging2
WHERE rating = 'NEW' OR rating = '--';

-- Standardise rating to numeric
UPDATE swiggy_staging2
SET rating = CAST(rating AS DECIMAL(2,1))
WHERE rating NOT IN ('NEW', '--');


SELECT COUNT(*) FROM swiggy_staging2;

SELECT * FROM swiggy_staging2;


-- Q1: How many restaurants are listed per city?
SELECT city, count(*) AS total_restaurants 
FROM swiggy_analyse.swiggy_staging2
GROUP BY city
ORDER BY total_restaurants DESC
LIMIT 10;

-- Q2: What are the most popular cuisines across India?
SELECT cuisine, count(*) AS COUNT
FROM swiggy_analyse.swiggy_staging2
GROUP BY cuisine
ORDER BY COUNT DESC
LIMIT 10;

-- Q3: Which restaurant chains have the most branches?
SELECT name, count(*) AS Branches
FROM swiggy_analyse.swiggy_staging2
GROUP BY name
ORDER BY Branches DESC
LIMIT 10;

-- Q4: Top 5 cities with highest average restaurant rating?
SELECT city,
       ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating,
       COUNT(*) AS total_restaurants
FROM swiggy_analyse.swiggy_staging2
GROUP BY city
HAVING COUNT(*) > 50
ORDER BY avg_rating DESC
LIMIT 5;

-- Q5: What is the average cost for two across cities?
SELECT 
    city,
    ROUND(AVG(CAST(REPLACE(cost, ',', '') AS DECIMAL)), 0) AS avg_cost
FROM swiggy_analyse.swiggy_staging2
WHERE cost IS NOT NULL
GROUP BY city
ORDER BY avg_cost DESC
LIMIT 10;

-- Q6: Which cuisines have the highest average rating?
SELECT cuisine, ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating, COUNT(*) AS reataurant_count
FROM swiggy_analyse.swiggy_staging2
GROUP BY cuisine
ORDER BY avg_rating DESC
LIMIT 10;

-- Q7: Restaurants with rating above 4.5 and more than 100 ratings
SELECT name, city, rating, rating_count, cost
FROM swiggy_analyse.swiggy_staging2
WHERE CAST(rating AS FLOAT) >= 4.5
  AND CAST(REPLACE(rating_count, '+', '') AS DECIMAL) >= 100
ORDER BY rating DESC
LIMIT 20;

-- Q8: Business insight — which city has best value for money?
-- (high rating, low cost)
SELECT city,
       ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating,
       ROUND(AVG(CAST(REPLACE(cost, ',', '') AS DECIMAL)), 0) AS avg_cost
FROM swiggy_analyse.swiggy_staging2
GROUP BY city
HAVING COUNT(*) > 30
ORDER BY avg_rating DESC, avg_cost ASC
LIMIT 10;



















