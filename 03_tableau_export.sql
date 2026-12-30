
SELECT COUNT(*)
FROM happiness;

CREATE VIEW happiness_full AS
SELECT h.country, h.year, h.life_ladder, h.log_gdp, h.social_support, h.life_expectancy, 
h.freedom, h.generosity, h.corruption, h.positive_affect, h.negative_affect, r.region, r.subregion
FROM happiness AS h
LEFT JOIN region AS r
ON h.country = r.country;

SELECT COUNT(*)
FROM happiness_full;

CREATE VIEW crisis_financial AS
WITH fin AS (
    SELECT country,
           AVG(CASE WHEN year BETWEEN 2006 AND 2007 THEN life_ladder END) AS before_avg,
           AVG(CASE WHEN year BETWEEN 2009 AND 2010 THEN life_ladder END) AS during_avg,
           AVG(CASE WHEN year BETWEEN 2012 AND 2013 THEN life_ladder END) AS after_avg
    FROM happiness
    GROUP BY country
)
SELECT r.subregion,
       COUNT(*)                                   AS countries,
       ROUND(AVG(f.during_avg - f.before_avg), 2) AS avg_change_during,
       ROUND(AVG(f.after_avg  - f.before_avg), 2) AS avg_change_after
FROM fin AS f
JOIN region AS r
  ON f.country = r.country
WHERE f.before_avg IS NOT NULL
  AND f.during_avg IS NOT NULL
  AND f.after_avg  IS NOT NULL
GROUP BY r.subregion;

SELECT *
FROM crisis_financial;


CREATE VIEW crisis_covid AS
WITH cov AS (
    SELECT country,
           AVG(CASE WHEN year BETWEEN 2018 AND 2019 THEN life_ladder END) AS before_avg,
           AVG(CASE WHEN year BETWEEN 2020 AND 2021 THEN life_ladder END) AS during_avg,
           AVG(CASE WHEN year BETWEEN 2022 AND 2023 THEN life_ladder END) AS after_avg
    FROM happiness
    GROUP BY country
)
SELECT r.subregion,
       COUNT(*)                                   AS countries,
       ROUND(AVG(c.during_avg - c.before_avg), 2) AS avg_change_during,
       ROUND(AVG(c.after_avg  - c.during_avg), 2) AS avg_change_during_to_after,
	   ROUND(AVG(c.after_avg - c.before_avg), 2) AS change_total
FROM cov AS c
JOIN region AS r
  ON c.country = r.country
WHERE c.before_avg IS NOT NULL
  AND c.during_avg IS NOT NULL
  AND c.after_avg  IS NOT NULL
GROUP BY r.subregion;


SELECT *
FROM crisis_covid;





