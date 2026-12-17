-- =====================================================
-- 02_analysis.sql
-- Project: World Happiness Analysis (SQL)
-- Main measure: life_ladder (happiness score, 0-10)
--
-- How to read the measures:
--   life_ladder: happiness score, 0-10 (main measure).
--   log_gdp: income per person on a log scale. A difference of 0.1 is about 10% more
--     or less income (approximate, less exact for large changes, e.g. -0.24 is about -21%).
--   social_support, freedom: share of people answering yes (0-1), so +0.10 means
--     about 10 percentage points more people.
--   corruption: higher = more corruption perceived (so a rise is bad).
--   generosity: can be negative (it is measured relative to what's expected for that income).
--
-- Each question has: Question, Prediction (written before running), query,
-- Result, Finding (was the prediction right?), Note (limits and choices).
-- =====================================================


-- =====================================================
-- Overview
-- Question: Which years and how many countries does the data cover?
-- =====================================================
SELECT MIN(year)               AS first_year,
       MAX(year)               AS last_year,
       COUNT(DISTINCT country) AS countries,
       COUNT(*)                AS rows
FROM happiness;

-- Result: 2005-2023, 165 countries, 2,363 rows.
-- Note: 165 countries x 19 years = 3,135 rows, so about a quarter
-- of country-years are missing. Not every country is surveyed every year.


-- =====================================================
-- Q1: Happiest countries
-- Question: Which countries were the happiest in 2023?
-- =====================================================
SELECT country, life_ladder
FROM happiness
WHERE year = 2023
ORDER BY life_ladder DESC
LIMIT 10;

-- Result: Finland 7.70, Iceland 7.56, Denmark 7.50, Costa Rica 7.38,
--   Netherlands 7.26, Norway 7.25, Sweden 7.16...
-- Finding: The Nordic countries dominate the top. Costa Rica (4th) is a surprise:
--   it is much poorer than the others, a first hint that money isn't everything.


-- =====================================================
-- Q2: Lithuania vs France over time
-- Question: Is France happier than Lithuania, and how has each changed over time?
-- Prediction:
--   1. France is happier than Lithuania.
--   2. Lithuania's happiness has grown more over the years.
-- =====================================================

-- Both countries, one row per country per year
SELECT year, country, life_ladder
FROM happiness
WHERE country IN ('Lithuania', 'France')
ORDER BY year, country;

-- Same data side by side (one row per year, a SQL "pivot")
SELECT year,
       MAX(CASE WHEN country = 'Lithuania' THEN life_ladder END) AS lithuania,
       MAX(CASE WHEN country = 'France'    THEN life_ladder END) AS france
FROM happiness
WHERE country IN ('Lithuania', 'France')
GROUP BY year
ORDER BY year;

-- Result: France ahead every year from 2006 to 2020 (e.g. 2010: 6.80 vs 5.07).
--   Lithuania ahead in 2021 and 2022 (2022: 7.04 vs 6.61). 2023: tied (6.553 vs 6.557).
--   Change 2006-2023: Lithuania +0.60 (5.95 -> 6.55), France -0.03 (6.58 -> 6.56).
--   Lithuania's lowest point: 5.07 in 2010. It rose about 1.5 points since then.
-- Finding: Prediction 1 right until 2020, but Lithuania has caught up.
--   Prediction 2 confirmed: France stayed stable while Lithuania fell around
--   2009-2010 (financial crisis) and then climbed steadily.
-- Note: Compared 2006 -> 2023 because Lithuania has no 2005 data and France
--   has no 2007 data. France's 2005 value (7.09) is unusually high, so treat it with caution.


-- =====================================================
-- Q3: Biggest changes, 2008-2023
-- Question: Which countries' happiness changed the most between 2008 and 2023?
-- Prediction:
--   1. Poorer European countries have risen, wealthier ones have fallen.
--   2. Middle Eastern countries have stayed the same or fallen.
--   3. The rest of the world varies, with both rises and falls.
-- =====================================================

-- Choosing the start year: how many countries were surveyed each year?
SELECT year, COUNT(*) AS countries
FROM happiness
GROUP BY year
ORDER BY year;

-- Note: 2008 chosen as the start year: 110 countries surveyed (vs 27 in 2005,
--   89 in 2006), both Lithuania and France included, and it is the year
--   before the 2009-2010 financial crisis.

-- Change in happiness between 2008 and 2023, per country
SELECT a.country,
       a.life_ladder AS score_2008,
       b.life_ladder AS score_2023,
       ROUND(b.life_ladder - a.life_ladder, 2) AS change
FROM happiness AS a
JOIN happiness AS b
  ON a.country = b.country
WHERE a.year = 2008
  AND b.year = 2023
ORDER BY change DESC;

-- Result: 102 countries have data in both years.
--   Biggest rises: Philippines +1.59, Togo +1.56, Kosovo +1.36, China +1.30, El Salvador +1.29.
--   Biggest falls: Afghanistan -2.28, Botswana -2.12, Zambia -1.04, Lebanon -1.01, Bangladesh -0.94.
--   Lithuania +1.00 (17th-18th of 102, tied with Uruguay), France -0.45.
-- Finding:
--   1. Confirmed. Poorer European countries rose the most: Kosovo +1.36, Georgia +1.20,
--      Latvia +1.15, Lithuania +1.00, Estonia +0.98. Most wealthy Western countries fell:
--      Spain -0.84, United States -0.76, Ireland -0.75, Canada -0.64, France -0.45.
--      Exceptions: Iceland +0.67, Germany +0.27, Finland about flat (+0.03).
--   2. Partly confirmed. Lebanon (-1.01), Egypt (-0.75), Jordan (-0.64) and Israel (-0.48)
--      fell, Iran and Saudi Arabia stayed about the same, but Iraq rose (+0.88).
--   3. Confirmed. Many countries in Asia and Latin America rose (Philippines, China,
--      El Salvador, Nicaragua), while the biggest falls were in countries hit by
--      political or economic crises (Afghanistan, Lebanon, Sri Lanka), plus Botswana,
--      where the reasons are less clear.
--   Overall: countries that were happiest in 2008 mostly fell, and many of the least
--   happy rose, so countries have moved closer together.
-- Note: Part of this "moving closer together" may be regression to the mean:
--   an unusually high or low score in one year tends to move back towards the average
--   later, partly by chance. Checked in Q4.
--   Only countries with data in both 2008 and 2023 are included.


-- =====================================================
-- Q3.1: The biggest falls
-- Question: What changed in the countries with the biggest falls? (2008 vs 2023)
-- Prediction: None (exploratory follow-up to Q3).
-- =====================================================

-- Raw values in 2008 and 2023 for the 5 biggest falls, plus Sri Lanka (6th)
SELECT country, year, life_ladder, log_gdp, life_expectancy, social_support, freedom, corruption
FROM happiness
WHERE country IN ('Afghanistan', 'Botswana', 'Zambia', 'Lebanon', 'Bangladesh', 'Sri Lanka')
  AND year IN (2008, 2023)
ORDER BY country, year;

-- Result:
--   Afghanistan: freedom fell from 0.72 to 0.23 (largest change of any factor). GDP missing for 2023.
--   Botswana: GDP slightly up, but social support (0.83 -> 0.70) and freedom (0.86 -> 0.74) fell.
--   Zambia: almost every factor improved (GDP +0.20, freedom +0.14, less corruption),
--     yet happiness fell by 1.04.
--   Lebanon: the only one with lower income (log GDP -0.24, about 21% less per person).
--   Bangladesh: GDP grew strongly (+0.74, about 2x) and freedom rose (+0.31),
--     yet happiness fell by 0.94.
--   Sri Lanka: GDP higher than in 2008, but freedom fell and perceived corruption rose.
--   Life expectancy rose in all six countries.
-- Finding: The biggest falls were mostly not about money: in 4 of 5 countries with GDP data,
--   income was the same or higher. Where happiness fell sharply, freedom or social support often
--   fell too (Afghanistan, Botswana). Only Lebanon's fall matches a drop in income.
--   In Zambia and Bangladesh, happiness fell even though the measured factors improved.
-- Note: Only 6 countries and 2 years each, so these are examples, not proof.
--   Comparing 2008 with 2023 hides short-term shocks (e.g. Sri Lanka's 2022 crisis).
--   The data doesn't measure everything that affects happiness (e.g. inflation, political tensions).


-- =====================================================
-- Q3.2: The biggest rises
-- Question: What changed in the countries with the biggest rises? (2008 vs 2023)
-- Prediction:
--   1. Depending on the country, the biggest influences came from changes in freedom,
--      GDP, social support or corruption.
--   2. Life expectancy rose in all countries.
-- =====================================================

-- Change in each factor between 2008 and 2023, 5 biggest rises
SELECT a.country,
       ROUND(b.life_ladder     - a.life_ladder, 2)     AS happiness_change,
       ROUND(b.log_gdp         - a.log_gdp, 2)         AS gdp_change,
       ROUND(b.life_expectancy - a.life_expectancy, 1) AS life_exp_change,
       ROUND(b.social_support  - a.social_support, 2)  AS social_support_change,
       ROUND(b.freedom         - a.freedom, 2)         AS freedom_change,
       ROUND(b.corruption      - a.corruption, 2)      AS corruption_change
FROM happiness AS a
JOIN happiness AS b
  ON a.country = b.country
WHERE a.year = 2008
  AND b.year = 2023
ORDER BY happiness_change DESC
LIMIT 5;

-- Raw values in 2008 and 2023 for the 5 biggest rises
SELECT country, year, life_ladder, log_gdp, life_expectancy, social_support, freedom, corruption
FROM happiness
WHERE country IN ('Philippines', 'Togo', 'Kosovo', 'China', 'El Salvador')
  AND year IN (2008, 2023)
ORDER BY country, year;

-- Result:
--   All five had strong income growth (log GDP +0.25 to +0.95).
--   Togo: social support +0.26, freedom +0.38, less corruption (-0.25).
--   El Salvador: freedom +0.31, less corruption (-0.24).
--   China: GDP +0.95 (about 2.5x), but freedom fell slightly (-0.06).
--   Kosovo: life expectancy and freedom missing.
-- Finding:
--   1. Partly confirmed: GDP rose in all five risers, so economic growth was the common
--      factor. Freedom and less corruption mattered in some countries (Togo, El Salvador).
--      Social support rose clearly only in Togo.
--   2. Confirmed: life expectancy rose in all 10 countries with data (risers and fallers),
--      so better health did not prevent falls in happiness.
--   Overall: every big riser grew economically, but so did most of the big fallers,
--   so growth alone doesn't explain the changes. (Tested on all countries in Q7.)


-- =====================================================
-- Q4: Are countries moving closer together?
-- Question: Did the countries that were happiest in 2008 fall more,
-- and the least happy rise more?
-- Prediction:
--   1. Countries are moving towards the middle: the least happy rose
--      and the happiest fell.
--   2. The least happy countries rose more than the happiest countries fell.
-- =====================================================
SELECT CASE
           WHEN a.life_ladder < 5   THEN '1) Low (under 5)'
           WHEN a.life_ladder < 6.5 THEN '2) Middle (5 to 6.5)'
           ELSE                          '3) High (6.5 and above)'
       END                                          AS level_2008,
       COUNT(*)                                     AS countries,
       ROUND(AVG(a.life_ladder), 2)                 AS avg_2008,
       ROUND(AVG(b.life_ladder), 2)                 AS avg_2023,
       ROUND(AVG(b.life_ladder - a.life_ladder), 2) AS avg_change
FROM happiness AS a
JOIN happiness AS b
  ON a.country = b.country
WHERE a.year = 2008
  AND b.year = 2023
GROUP BY level_2008
ORDER BY level_2008;

-- Result:
--   Low (under 5):         40 countries, 4.35 -> 4.66, average change +0.31
--   Middle (5 to 6.5):     37 countries, 5.49 -> 5.86, average change +0.36
--   High (6.5 and above):  25 countries, 7.17 -> 6.91, average change -0.26
--   Gap between High and Low: 2.82 points in 2008, 2.25 in 2023.
-- Finding:
--   1. Confirmed: the happiest countries fell (-0.26) while the least happy rose (+0.31).
--      But the middle group rose the most (+0.36), so the pattern is "everyone below 6.5
--      rose, the top fell" rather than a simple move towards the middle.
--   2. Only marginally confirmed: the rise (+0.31) and the fall (-0.26) are about the same size.
--   Overall: countries have moved closer together. The gap between the happiest and least
--   happy groups shrank by about half a point.
-- Note: Groups are based on single-year scores (2008 and 2023), so part of the pattern may be
--   regression to the mean. Thresholds (5 and 6.5) were chosen to give groups of similar size
--   (40 / 37 / 25). Checked with multi-year averages in Q4.1.


-- =====================================================
-- Q4.1 A: Robustness check with 3-year averages
-- Question: Does the pattern from Q4 hold when comparing 3-year averages
-- (2008-2010 vs 2021-2023) instead of single years?
-- Prediction: None written (direct check of Q4).
-- =====================================================
WITH early AS (
    -- Step 1: each country's average happiness in 2008-2010
    SELECT country, AVG(life_ladder) AS avg_early
    FROM happiness
    WHERE year BETWEEN 2008 AND 2010
    GROUP BY country
),
late AS (
    -- Step 2: each country's average happiness in 2021-2023
    SELECT country, AVG(life_ladder) AS avg_late
    FROM happiness
    WHERE year BETWEEN 2021 AND 2023
    GROUP BY country
)
-- Step 3: match the two periods by country, group by early level, compare
SELECT CASE
           WHEN e.avg_early < 5   THEN '1) Low (under 5)'
           WHEN e.avg_early < 6.5 THEN '2) Middle (5 to 6.5)'
           ELSE                        '3) High (6.5 and above)'
       END                                     AS level_early,
       COUNT(*)                                AS countries,
       ROUND(AVG(e.avg_early), 2)              AS avg_2008_2010,
       ROUND(AVG(l.avg_late), 2)               AS avg_2021_2023,
       ROUND(AVG(l.avg_late - e.avg_early), 2) AS avg_change
FROM early AS e
JOIN late AS l
  ON e.country = l.country
GROUP BY level_early
ORDER BY level_early;

-- Result (2008-2010 vs 2021-2023):
--   Low (under 5):         51 countries, 4.37 -> 4.60, average change +0.23
--   Middle (5 to 6.5):     53 countries, 5.64 -> 5.87, average change +0.23
--   High (6.5 and above):  28 countries, 7.14 -> 6.89, average change -0.25
--   Gap between High and Low: 2.77 points -> 2.29 points.
-- Finding: Same direction as Q4. The High group's fall is unchanged (-0.26 vs -0.25),
--   while the rises are smaller (Low +0.31 -> +0.23, Middle +0.36 -> +0.23).
-- Note: 132 countries included (vs 102 in Q4), because a country only needs data
--   in at least one year of each period.


-- =====================================================
-- Q4.1 B: Robustness check with calmer years
-- Question: Does the pattern hold when comparing calmer periods without the
-- financial crisis or COVID (2011-2013 vs 2017-2019)?
-- Prediction: The pattern will be weaker, because the period is shorter (about
--   6 years instead of 13) and has no major global crisis, but the happiest
--   countries will still fall and the others will still rise.
-- =====================================================
WITH early AS (
    -- Step 1: each country's average happiness in 2011-2013
    SELECT country, AVG(life_ladder) AS avg_early
    FROM happiness
    WHERE year BETWEEN 2011 AND 2013
    GROUP BY country
),
late AS (
    -- Step 2: each country's average happiness in 2017-2019
    SELECT country, AVG(life_ladder) AS avg_late
    FROM happiness
    WHERE year BETWEEN 2017 AND 2019
    GROUP BY country
)
-- Step 3: match the two periods by country, group by early level, compare
SELECT CASE
           WHEN e.avg_early < 5   THEN '1) Low (under 5)'
           WHEN e.avg_early < 6.5 THEN '2) Middle (5 to 6.5)'
           ELSE                        '3) High (6.5 and above)'
       END                                     AS level_early,
       COUNT(*)                                AS countries,
       ROUND(AVG(e.avg_early), 2)              AS avg_2011_2013,
       ROUND(AVG(l.avg_late), 2)               AS avg_2017_2019,
       ROUND(AVG(l.avg_late - e.avg_early), 2) AS avg_change
FROM early AS e
JOIN late AS l
  ON e.country = l.country
GROUP BY level_early
ORDER BY level_early;

-- Result (2011-2013 vs 2017-2019):
--   Low (under 5):         58 countries, 4.33 -> 4.52, average change +0.20
--   Middle (5 to 6.5):     60 countries, 5.64 -> 5.78, average change +0.14
--   High (6.5 and above):  29 countries, 7.13 -> 6.94, average change -0.19
--   Gap between High and Low: 2.80 points -> 2.42 points.
-- Finding: Prediction partly confirmed. The direction is the same as in Q4 and Q4.1 A:
--   the happiest countries fell, the others rose. The changes are smaller, but the period is
--   also shorter (about 6 years vs 13). Per year, the fall of the happiest countries was
--   at least as fast as in Q4.1 A. So the pattern is not caused by the crisis years.
--   In the calm period, the least happy countries rose the most (+0.20 vs +0.14).
-- Note: Q4.1 A's periods both include global shocks (financial crisis 2008-2010,
--   COVID 2021), so a calm period was chosen as a second check. Smaller changes are
--   expected over a shorter span. What matters is whether the direction is the same.


-- =====================================================
-- Q4 overall conclusion
-- In all three comparisons (single years, 3-year averages, calm years), the happiest
-- countries became less happy (-0.19 to -0.26) while the others rose (+0.14 to +0.36).
-- The pattern holds with averages and without the crisis years, so it is not just chance
-- or an effect of the financial crisis and COVID: countries really have moved closer
-- together. Part of the rise in Q4 was single-year noise (smaller with averages), but the
-- fall of the happiest countries was the same in every version.
-- =====================================================


-- =====================================================
-- Q5: Crises and recovery
-- Question: How hard were countries hit by the financial crisis and by COVID,
-- and did they recover?
-- First: choose the years, based on how many countries have data.
-- =====================================================

-- Check 1: how many countries have data in each key year?
SELECT year, COUNT(*) AS countries
FROM happiness
WHERE year IN (2007, 2008, 2009, 2010, 2011, 2012, 2019, 2020, 2021, 2022, 2023)
GROUP BY year
ORDER BY year;
-- Result: 2007 102, 2008 110, 2009 114, 2010 124, 2011 146, 2012 141,
--   2019 143, 2020 116, 2021 122, 2022 140, 2023 138.

-- Check 2: how many countries have data in all three years of each crisis?
-- Financial crisis: 2007 (before), 2009 (during), 2012 (after)
SELECT COUNT(*) AS countries_with_all_3_years
FROM (
    SELECT country
    FROM happiness
    WHERE year IN (2007, 2009, 2012)
    GROUP BY country
    HAVING COUNT(*) = 3
);
-- Result: 84

-- COVID: 2019 (before), 2020 (during), 2023 (after)
SELECT COUNT(*) AS countries_with_all_3_years
FROM (
    SELECT country
    FROM happiness
    WHERE year IN (2019, 2020, 2023)
    GROUP BY country
    HAVING COUNT(*) = 3
);
-- Result: 111

-- Note: Years chosen: financial crisis 2007 / 2009 / 2012 (84 countries with all three),
--   COVID 2019 / 2020 / 2023 (111 countries). 2007 is before the crisis began (late 2008)
--   and 2009 its worst year. 2020 was the first COVID year. France has no 2007 data,
--   so it is not in the financial-crisis comparison. 2020 surveys were disrupted by COVID
--   (fewer countries, some interviewed differently).


-- =====================================================
-- Q5.1: Financial crisis (2007 before, 2009 during, 2012 after)
-- Question: Which countries were hit hardest, and did they recover by 2012?
-- Prediction: The richest North American and Western European countries were hit hardest,
--   other European countries too. Asia was hit least, as it was less connected to the US.
-- =====================================================
WITH fin AS (
    -- One row per country, with the three years side by side
    SELECT country,
           MAX(CASE WHEN year = 2007 THEN life_ladder END) AS before_2007,
           MAX(CASE WHEN year = 2009 THEN life_ladder END) AS during_2009,
           MAX(CASE WHEN year = 2012 THEN life_ladder END) AS after_2012
    FROM happiness
    WHERE year IN (2007, 2009, 2012)
    GROUP BY country
    HAVING COUNT(*) = 3
)
SELECT country,
       before_2007,
       during_2009,
       after_2012,
       ROUND(during_2009 - before_2007, 2) AS change_during,
       ROUND(after_2012  - before_2007, 2) AS change_after
FROM fin
ORDER BY change_during ASC;

-- Result: 84 countries. During the crisis (2007 -> 2009): 39 fell, 44 rose, 1 flat.
--   Hardest hit: Saudi Arabia -1.12, Ghana -1.02, Tanzania -0.91, Malaysia -0.85, Spain -0.80.
--   United States -0.35, Canada +0.01, Germany +0.22, United Kingdom +0.11.
--   Biggest rises: El Salvador +1.54, Zambia +1.26, Ecuador +1.03 (Latin America rose strongly).
--   By 2012 (vs 2007): Greece -1.55, Egypt -1.34, Senegal -1.01, Italy -0.73, Spain -0.70.
--   Lithuania: -0.34 in 2009, back to about its 2007 level by 2012 (-0.04).
-- Finding: Prediction mostly not confirmed. Southern Europe was hit hard (Spain, Greece, Italy),
--   but Germany, the UK and Canada were barely affected, and the US less than several Asian
--   countries (Malaysia, India, China). More countries rose than fell, especially in Latin
--   America. Southern Europe did not recover by 2012: Greece fell further during the euro
--   debt crisis.
-- Note: A single "during" year misses countries whose worst year came later
--   (e.g. Lithuania 2010, Greece 2011-2012). Changes between 2007 and 2009 are not caused
--   only by the financial crisis. Countries also had their own events. Small changes
--   (about +/- 0.2) may be noise.


-- =====================================================
-- Q5.2: COVID (2019 before, 2020 during, 2023 after)
-- Question: Which countries were hit hardest by COVID, and did they recover by 2023?
-- Prediction:
--   1. Most countries became less happy in 2020, because of lockdowns, illness
--      and economic uncertainty.
--   2. Countries with long, strict lockdowns or many deaths fell the most.
--   3. Most countries were back to about their 2019 level by 2023.
-- =====================================================
WITH covid AS (
    -- One row per country, with the three years side by side
    SELECT country,
           MAX(CASE WHEN year = 2019 THEN life_ladder END) AS before_2019,
           MAX(CASE WHEN year = 2020 THEN life_ladder END) AS during_2020,
           MAX(CASE WHEN year = 2023 THEN life_ladder END) AS after_2023
    FROM happiness
    WHERE year IN (2019, 2020, 2023)
    GROUP BY country
    HAVING COUNT(*) = 3
)
SELECT country,
       before_2019,
       during_2020,
       after_2023,
       ROUND(during_2020 - before_2019, 2) AS change_during,
       ROUND(after_2023  - before_2019, 2) AS change_after
FROM covid
ORDER BY change_during ASC;

-- Result: 111 countries. In 2020: 56 fell, 52 rose, 3 unchanged.
--   Hardest hit: Lebanon -1.39, Philippines -1.19, Peru -1.00, El Salvador -0.99,
--   Bahrain -0.92, Dominican Republic -0.84.
--   Rich Western countries barely changed in 2020: United States +0.08, Germany +0.28,
--   France +0.02, Italy +0.04, Spain +0.04, United Kingdom -0.36.
--   By 2023 (vs 2019): many Western countries were lower: Switzerland -0.72, Austria -0.56,
--   United Kingdom -0.50, United States -0.42, Germany -0.24.
--   The hardest-hit countries of 2020 mostly recovered: Philippines -0.08, Peru -0.06,
--   El Salvador +0.03.
--   Lithuania: +0.33 in 2020, +0.49 by 2023. France: +0.02 in 2020, -0.13 by 2023.
-- Finding:
--   1. Not confirmed: only about half of the countries became less happy in 2020.
--   2. Partly confirmed: countries with long, strict lockdowns fell sharply (Philippines, Peru),
--      but countries with very high death tolls early on (Italy, Spain, United States)
--      barely changed.
--   3. Mixed: the hardest-hit countries of 2020 mostly recovered by 2023, but many rich
--      Western countries that were stable in 2020 were lower by 2023, so their fall came
--      after the first pandemic year. This matches Q4 (the happiest countries falling).
-- Note: Lebanon's 2020 fall also reflects its economic collapse and the Beirut explosion,
--   not only COVID. In 2020, many surveys were done by phone instead of face to face,
--   which may change who was reached, so some 2020 changes (e.g. Zambia, Nigeria, India)
--   should be treated with caution. Possible reasons for the post-2020 fall in Western
--   countries (inflation, energy crisis, war in Ukraine) are not measured in this data.


-- =====================================================
-- Q6.1 A: Which subregion was hit hardest by the financial crisis?
-- Same 84 countries and years as Q5.1 (2007 / 2009 / 2012),
-- averaged by UN subregion.
-- Prediction: Same as Q5.1 (Northern America and Western Europe hit hardest, Asia least).
-- =====================================================
WITH fin AS (
    SELECT country,
           MAX(CASE WHEN year = 2007 THEN life_ladder END) AS before_2007,
           MAX(CASE WHEN year = 2009 THEN life_ladder END) AS during_2009,
           MAX(CASE WHEN year = 2012 THEN life_ladder END) AS after_2012
    FROM happiness
    WHERE year IN (2007, 2009, 2012)
    GROUP BY country
    HAVING COUNT(*) = 3
)
SELECT r.subregion,
       COUNT(*)                                     AS countries,
       ROUND(AVG(f.during_2009 - f.before_2007), 2) AS avg_change_during,
       ROUND(AVG(f.after_2012  - f.before_2007), 2) AS avg_change_after
FROM fin AS f
JOIN region AS r
  ON f.country = r.country
GROUP BY r.subregion
ORDER BY avg_change_during ASC;

-- Result: 84 countries (matches Q5.1, so no country was lost or counted twice in the join).
--   Largest falls: Northern Africa -0.48 (1 country), Eastern Asia -0.31 (3),
--   South-eastern Asia -0.19 (6), Northern America -0.17 (2), Southern Europe -0.12 (10).
--   Largest rises: Latin America and the Caribbean +0.52 (17), Western Europe +0.22 (1).
-- Note: Many subregions have only 1-3 countries, and Western Europe has only 1.
--   Checked why below.

-- Check: which years does each Western European country have?
SELECT h.country,
       MAX(CASE WHEN h.year = 2007 THEN 'yes' ELSE '-' END) AS has_2007,
       MAX(CASE WHEN h.year = 2009 THEN 'yes' ELSE '-' END) AS has_2009,
       MAX(CASE WHEN h.year = 2012 THEN 'yes' ELSE '-' END) AS has_2012
FROM happiness AS h
JOIN region AS r
  ON h.country = r.country
WHERE r.subregion = 'Western Europe'
GROUP BY h.country;

-- Result: 7 Western European countries in the data, but only Germany has all three years.
--   Austria has only 2012. Belgium and the Netherlands miss 2009.
--   France, Luxembourg and Switzerland miss 2007.
-- Decision: the rule "exactly these three years" is too strict. Redone with
--   2-year windows in Q6.1 B.


-- =====================================================
-- Q6.1 B: Same question, with 2-year windows
-- Why: in Q6.1 A, only 1 of 7 Western European countries
-- had all three exact years (2007, 2009, 2012).
-- Windows: before = 2006-07, during = 2009-10, after = 2012-13
-- (2008 left out: the crisis started mid-year, so it is neither
-- clearly "before" nor "during").
-- =====================================================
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
GROUP BY r.subregion
ORDER BY avg_change_during ASC;

-- Result (114 countries, Q6.1 A had 84):
--   Biggest falls during (subregions with 5+ countries):
--     Southern Europe -0.14 (12), Northern Europe -0.11 (8), Southern Asia -0.08 (5)
--   Rises during: Latin America and the Caribbean +0.52 (19), Eastern Europe +0.10 (10)
--   Western Europe +0.02 (6), Northern America -0.05 (2)
-- Finding: Partly wrong prediction. Europe was hit, but mostly Southern and
--   Northern Europe, not Western Europe, which stayed flat. Southern Europe is the
--   only large group still below its pre-crisis level in 2012-13, which fits the
--   eurozone debt crisis that followed. Latin America rose strongly during the
--   crisis in both versions. Asia was mixed rather than "least affected":
--   Southern Asia fell, Eastern and South-eastern Asia stayed flat.
--   Overall, regional changes were small (no large group fell more than 0.15).
--   The big falls seen in Q5.1 were individual countries.
-- Note: B is the main result, because A kept only 84 countries and 1 of 7 Western
--   European countries. Large groups give the same direction in A and B.
--   Eastern Asia's fall in A (-0.31, 3 countries) disappeared in B (6 countries).
--   Northern Africa (1 country), Northern America and Australia/NZ (2 each)
--   are too small to draw conclusions from.


-- =====================================================
-- Q6.2: Which subregion was hit hardest by COVID, and when?
-- Windows: before = 2018-19, during = 2020-21, after = 2022-23
-- (windows from the start, because of the coverage gaps seen in Q6.1 A.
--  2020 has only 116 countries.)
-- Prediction: Wealthier subregions (Western/Northern Europe, Northern America,
--   Australia/NZ) were fine during COVID and fell afterwards. Poorer subregions
--   (e.g. Sub-Saharan Africa, Southern Asia, Latin America) were hit harder at
--   the beginning.
-- =====================================================
WITH covid AS (
    SELECT country,
           AVG(CASE WHEN year BETWEEN 2018 AND 2019 THEN life_ladder END) AS before_avg,
           AVG(CASE WHEN year BETWEEN 2020 AND 2021 THEN life_ladder END) AS during_avg,
           AVG(CASE WHEN year BETWEEN 2022 AND 2023 THEN life_ladder END) AS after_avg
    FROM happiness
    GROUP BY country
)
SELECT r.subregion,
       COUNT(*)                                   AS countries,
       ROUND(AVG(c.during_avg - c.before_avg), 2) AS change_during,
       ROUND(AVG(c.after_avg  - c.during_avg), 2) AS change_during_to_after,
       ROUND(AVG(c.after_avg  - c.before_avg), 2) AS change_total
FROM covid AS c
JOIN region AS r
  ON c.country = r.country
WHERE c.before_avg IS NOT NULL
  AND c.during_avg IS NOT NULL
  AND c.after_avg  IS NOT NULL
GROUP BY r.subregion
ORDER BY change_during ASC;

-- Result (125 countries):
--   Biggest early falls: Western Asia -0.31 (11), Latin America -0.23 (18)
--   Biggest later falls: Southern Asia -0.25 (7), Northern America -0.24 (2),
--   Western Europe -0.22 (6), Australia/NZ -0.16 (2)
--   Rose during: Eastern Europe +0.20 (9), Eastern Asia +0.17 (6)
-- Finding: Half right. Rich Western regions (Western Europe, Northern America,
--   Australia/NZ) were stable during COVID and fell afterwards, as predicted.
--   Northern Europe stayed flat throughout. Some poorer regions were hit early
--   (Latin America, Western Asia) but recovered. Latin America ended above its
--   2018-19 level. Sub-Saharan Africa, the largest group, barely changed.
--   So the timing difference shows up for rich Western regions, but "poor regions
--   were hit harder" is not true in general.
-- Note:
--   (1) The "after" window (2022-23) also includes other events, such as
--   high inflation and the war in Ukraine, so the later fall in rich regions
--   can't be blamed on COVID alone.
--   (2) Southern Asia's later fall comes from 3 of its 7 countries (Afghanistan,
--   Bangladesh, Sri Lanka). The other 4 rose (see Q6.2 check).
--   (3) 2020 survey-mode change (phone instead of face to face in many countries).
--   (4) Northern America and Australia/NZ have only 2 countries each.


-- =====================================================
-- Q6.2 check: Is Southern Asia's later fall driven by
-- Afghanistan and Sri Lanka rather than COVID?
-- Prediction: Afghanistan (Taliban takeover, 2021) and Sri Lanka (economic
--   crisis, 2022) explain most of the fall.
-- =====================================================

-- Step 1: each Southern Asian country separately
WITH covid AS (
    SELECT country,
           AVG(CASE WHEN year BETWEEN 2018 AND 2019 THEN life_ladder END) AS before_avg,
           AVG(CASE WHEN year BETWEEN 2020 AND 2021 THEN life_ladder END) AS during_avg,
           AVG(CASE WHEN year BETWEEN 2022 AND 2023 THEN life_ladder END) AS after_avg
    FROM happiness
    GROUP BY country
)
SELECT c.country,
       ROUND(c.during_avg - c.before_avg, 2) AS change_during,
       ROUND(c.after_avg  - c.during_avg, 2) AS change_during_to_after,
       ROUND(c.after_avg  - c.before_avg, 2) AS change_total
FROM covid AS c
JOIN region AS r
  ON c.country = r.country
WHERE r.subregion = 'Southern Asia'
  AND c.before_avg IS NOT NULL
  AND c.during_avg IS NOT NULL
  AND c.after_avg  IS NOT NULL
ORDER BY change_during_to_after ASC;
-- Result (during -> after): Afghanistan -1.07, Bangladesh -0.94, Sri Lanka -0.65,
--   Nepal +0.13, Iran +0.16, Pakistan +0.18, India +0.41.
--   Change during (2018-19 -> 2020-21): Pakistan -0.40, Afghanistan -0.10, Bangladesh -0.10,
--   the others rose (India +0.36).

-- Step 2: Southern Asia average without Afghanistan and Sri Lanka
WITH covid AS (
    SELECT country,
           AVG(CASE WHEN year BETWEEN 2018 AND 2019 THEN life_ladder END) AS before_avg,
           AVG(CASE WHEN year BETWEEN 2020 AND 2021 THEN life_ladder END) AS during_avg,
           AVG(CASE WHEN year BETWEEN 2022 AND 2023 THEN life_ladder END) AS after_avg
    FROM happiness
    GROUP BY country
)
SELECT COUNT(*)                                   AS countries,
       ROUND(AVG(c.during_avg - c.before_avg), 2) AS change_during,
       ROUND(AVG(c.after_avg  - c.during_avg), 2) AS change_during_to_after,
       ROUND(AVG(c.after_avg  - c.before_avg), 2) AS change_total
FROM covid AS c
JOIN region AS r
  ON c.country = r.country
WHERE r.subregion = 'Southern Asia'
  AND c.country NOT IN ('Afghanistan', 'Sri Lanka')
  AND c.before_avg IS NOT NULL
  AND c.during_avg IS NOT NULL
  AND c.after_avg  IS NOT NULL;

-- Result: without Afghanistan and Sri Lanka, 5 countries:
--   during +0.03, during -> after -0.01, total +0.02
-- Finding: Partly confirmed. Without Afghanistan and Sri Lanka the average is flat,
--   but Step 1 shows the remaining 5 were not flat: Bangladesh fell almost as much
--   (-0.94), and India rose (+0.41), so the two cancel out in the average.
--   Southern Asia has no shared pattern: 3 countries fell sharply after 2020-21
--   (Afghanistan, Bangladesh, Sri Lanka) and 4 rose (India, Pakistan, Iran, Nepal).
--   So the region's "later fall" is not a regional COVID effect. Afghanistan (2021
--   Taliban takeover) and Sri Lanka (2022 economic crisis) had their own crises.
--   Bangladesh's fall can't be explained with this data.
-- Note: Step 2 alone was misleading. An average can look flat when countries move
--   in opposite directions, so the country-by-country view (Step 1) is needed.


-- =====================================================
-- Q6 overall conclusion
-- The two crises hit different places. The financial crisis hit Southern Europe
-- hardest, and it was still below its pre-crisis level in 2012-13, while Latin
-- America rose. COVID hit Latin America and Western Asia early, but both recovered,
-- while rich Western regions fell only afterwards (when other events, such as
-- inflation and the war in Ukraine, also happened). In both crises, where a crisis
-- started was not where happiness fell most. Small subregions need care: their
-- averages can be driven by one or two countries (Eastern Asia in Q6.1 A), or hide
-- countries moving in opposite directions (Southern Asia in Q6.2).
-- =====================================================


-- =====================================================
-- Q7: When happiness rose or fell sharply, what else changed with it?
-- Same countries as Q3 (2008 vs 2023). Countries grouped by their
-- happiness change, then the average change in each factor per group.
-- Compare each factor DOWN the column (risers vs fallers), not across:
-- the factors use different scales.
-- Reminder: corruption higher = worse, so a rise in corruption is bad.
-- Prediction: Each country rose or fell for its own reasons, mostly economic
--   (GDP) or political (freedom, corruption). Fallers should show drops in GDP
--   and/or freedom and a rise in corruption, risers the opposite. Because the
--   reasons differ, the group averages may be mixed, with no single factor
--   standing out strongly.
-- =====================================================
WITH change AS (
    SELECT a.country,
           b.life_ladder     - a.life_ladder     AS d_happy,
           b.log_gdp         - a.log_gdp         AS d_gdp,
           b.social_support  - a.social_support  AS d_social,
           b.life_expectancy - a.life_expectancy AS d_health,
           b.freedom         - a.freedom         AS d_freedom,
           b.corruption      - a.corruption      AS d_corruption
    FROM happiness AS a
    JOIN happiness AS b
      ON a.country = b.country
    WHERE a.year = 2008
      AND b.year = 2023
)
SELECT CASE
           WHEN d_happy >=  0.5 THEN '1 Big rise'
           WHEN d_happy <= -0.5 THEN '3 Big fall'
           ELSE                      '2 Little change'
       END                         AS grp,
       COUNT(*)                    AS countries,
       ROUND(AVG(d_happy), 2)      AS avg_d_happy,
       ROUND(AVG(d_gdp), 2)        AS avg_d_gdp,
       ROUND(AVG(d_social), 3)     AS avg_d_social,
       ROUND(AVG(d_health), 1)     AS avg_d_health,
       ROUND(AVG(d_freedom), 3)    AS avg_d_freedom,
       ROUND(AVG(d_corruption), 3) AS avg_d_corruption
FROM change
GROUP BY grp
ORDER BY grp;

-- Result (102 countries: 34 big rise, 52 little change, 16 big fall):
--   GDP grew in all groups: +0.36 / +0.22 / +0.18 (about +43% / +25% / +20%)
--   Social support: +0.023 / -0.002 / -0.037
--   Life expectancy: +3.3 / +3.7 / +2.9 years
--   Freedom: +0.163 / +0.114 / -0.008
--   Corruption: -0.097 / -0.068 / -0.030 (lower = better)
-- Finding: Partly right. Political factors matter: freedom shows the largest
--   gap, with risers gaining about 16 points while fallers gained none.
--   But the economic part was wrong: even the countries whose happiness fell
--   got about 20% richer on average, so falling happiness did not come with
--   falling GDP. Social support, which I did not predict, is the only factor
--   that dropped for the fallers. Life expectancy rose everywhere and does
--   not separate the groups.
-- Note: (1) These are changes that happened together, not proof of cause.
--   (2) Freedom and social support come from the same survey as happiness, so
--   people who feel worse may also answer these questions more negatively.
--   (3) The fall group has only 16 countries, and extreme cases (e.g. Afghanistan,
--   Lebanon) may drive its averages. See Q7 checks A and B.
--   (4) GDP misses inflation, inequality and unemployment.
--   (5) Countries missing a factor in 2008 or 2023 are skipped for that factor only.


-- =====================================================
-- Q7 check A: the 16 big fallers one by one
-- =====================================================
WITH change AS (
    SELECT a.country,
           b.life_ladder    - a.life_ladder    AS d_happy,
           b.log_gdp        - a.log_gdp        AS d_gdp,
           b.social_support - a.social_support AS d_social,
           b.freedom        - a.freedom        AS d_freedom,
           b.corruption     - a.corruption     AS d_corruption
    FROM happiness AS a
    JOIN happiness AS b
      ON a.country = b.country
    WHERE a.year = 2008
      AND b.year = 2023
)
SELECT country,
       ROUND(d_happy, 2)      AS d_happy,
       ROUND(d_gdp, 2)        AS d_gdp,
       ROUND(d_social, 3)     AS d_social,
       ROUND(d_freedom, 3)    AS d_freedom,
       ROUND(d_corruption, 3) AS d_corruption
FROM change
WHERE d_happy <= -0.5
ORDER BY d_happy ASC;

-- Result: 16 countries.
--   Social support fell in 14 of 16 (not Zambia, Ghana). Average without
--   Afghanistan still -0.034.
--   Freedom: Afghanistan -0.49 drives the group average. Without it the
--   fallers' average is about +0.03 (risers +0.163). Bangladesh, Ukraine
--   and Italy gained freedom.
--   GDP: fell in Lebanon, Jordan, Ukraine. Flat in Italy, Spain, Austria,
--   Canada. Grew strongly in Bangladesh and Ireland.
-- Finding: My "each country has its own reasons" prediction holds for GDP,
--   freedom and corruption, which go in different directions across the
--   fallers. But social support is the one thing they almost all share: it fell
--   in 14 of 16 countries, and that isn't caused by one outlier. Afghanistan
--   alone pulled the fallers' average freedom down, so the size of the freedom
--   gap in Q7 is partly one country (check B tests the pattern by counting
--   countries instead). 6 of the 16 fallers are rich Western countries, which
--   matches the post-COVID fall in Q6.2.
-- Note: Ireland's GDP is inflated by multinational company accounting,
--   so its +0.73 overstates real income growth. Afghanistan has no GDP value.
--   Egypt and Jordan miss some factors. 16 countries is a small group.


-- =====================================================
-- Q7 check B: share of countries where each factor improved, per group
-- (countries with a missing value are left out for that factor)
-- Why: counting countries is less sensitive to one extreme value than averaging.
-- =====================================================
WITH change AS (
    SELECT a.country,
           b.life_ladder    - a.life_ladder    AS d_happy,
           b.log_gdp        - a.log_gdp        AS d_gdp,
           b.social_support - a.social_support AS d_social,
           b.freedom        - a.freedom        AS d_freedom,
           b.corruption     - a.corruption     AS d_corruption
    FROM happiness AS a
    JOIN happiness AS b
      ON a.country = b.country
    WHERE a.year = 2008
      AND b.year = 2023
)
SELECT CASE
           WHEN d_happy >=  0.5 THEN '1 Big rise'
           WHEN d_happy <= -0.5 THEN '3 Big fall'
           ELSE                      '2 Little change'
       END AS grp,
       COUNT(*) AS countries,
       ROUND(100.0 * AVG(CASE WHEN d_gdp        >  0 THEN 1 WHEN d_gdp        <= 0 THEN 0 END)) AS pct_gdp_up,
       ROUND(100.0 * AVG(CASE WHEN d_social     >  0 THEN 1 WHEN d_social     <= 0 THEN 0 END)) AS pct_social_up,
       ROUND(100.0 * AVG(CASE WHEN d_freedom    >  0 THEN 1 WHEN d_freedom    <= 0 THEN 0 END)) AS pct_freedom_up,
       ROUND(100.0 * AVG(CASE WHEN d_corruption <  0 THEN 1 WHEN d_corruption >= 0 THEN 0 END)) AS pct_corruption_better
FROM change
GROUP BY grp
ORDER BY grp;

-- Result (% of countries where the factor improved, missing values excluded):
--   Big rise (34):      GDP 97, social support 65, freedom 97, corruption 84
--   Little change (52): GDP 92, social support 42, freedom 78, corruption 74
--   Big fall (16):      GDP 73, social support 13, freedom 36, corruption 67
-- Finding: Freedom and social support separate risers from fallers most clearly
--   (61 and 52 points apart). GDP and corruption improved in most countries in
--   every group, including the fallers, so they separate the groups much less.
-- Note: A first version used SUM(CASE ... ELSE 0 END), which counted missing values
--   as "not improved", and raw counts were hard to compare across groups of
--   different sizes. Switched to AVG of 1/0 with NULL for missing values, which
--   gives a percentage and leaves missing countries out.


-- =====================================================
-- Q7 overall conclusion
-- Countries whose happiness rose or fell sharply between 2008 and 2023
-- differ most in freedom and social support, not in income. Most countries
-- got richer, including 73% of those whose happiness fell. Social support is
-- the clearest warning sign: it fell in 14 of 16 big fallers. The freedom
-- average for fallers was pulled down by Afghanistan, but counting countries
-- confirms the pattern (97% of risers vs 36% of fallers gained freedom).
-- These changes happened together. This data cannot show what caused what.
-- =====================================================
