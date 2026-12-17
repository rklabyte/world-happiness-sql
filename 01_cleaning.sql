-- =====================================================
-- 01_cleaning.sql
-- Project: World Happiness Analysis (SQL)
-- Data: World-happiness-report-updated_2024.csv from Kaggle,
--   https://www.kaggle.com/datasets/jainaru/world-happiness-report-2024-yearly-updated
--   (licence CC0, public domain). One row per country per year, 2005-2023.
-- Tool: SQLite (DB Browser for SQLite)
--
-- How to use this file: run it from top to bottom on a fresh import.
-- Steps 2-5 change the raw table, so they only work once (renaming a column
-- that was already renamed gives "no such column"). Step 6 is safe to rerun.
-- =====================================================


-- Step 1: Imported the CSV into a table called "happiness" (2,363 rows).


-- Step 2: Renamed columns to short names without spaces,
-- so they don't need quotes in every query.
ALTER TABLE happiness RENAME COLUMN "Country name" TO country;
ALTER TABLE happiness RENAME COLUMN "Life Ladder" TO life_ladder;
ALTER TABLE happiness RENAME COLUMN "Log GDP per capita" TO log_gdp;
ALTER TABLE happiness RENAME COLUMN "Social support" TO social_support;
ALTER TABLE happiness RENAME COLUMN "Healthy life expectancy at birth" TO life_expectancy;
ALTER TABLE happiness RENAME COLUMN "Freedom to make life choices" TO freedom;
ALTER TABLE happiness RENAME COLUMN "Generosity" TO generosity;
ALTER TABLE happiness RENAME COLUMN "Perceptions of corruption" TO corruption;
ALTER TABLE happiness RENAME COLUMN "Positive affect" TO positive_affect;
ALTER TABLE happiness RENAME COLUMN "Negative affect" TO negative_affect;


-- Step 3: log_gdp and generosity were imported as TEXT because of empty cells.
-- Changed both to REAL with DB Browser's Modify Table, so they sort and
-- compare as numbers. (Done in the program, not with SQL.)


-- Step 4: Turned empty cells into NULL (missing), so AVG and COUNT treat them correctly.
UPDATE happiness SET log_gdp         = NULL WHERE log_gdp         = '';
UPDATE happiness SET generosity      = NULL WHERE generosity      = '';
UPDATE happiness SET social_support  = NULL WHERE social_support  = '';
UPDATE happiness SET life_expectancy = NULL WHERE life_expectancy = '';
UPDATE happiness SET freedom         = NULL WHERE freedom         = '';
UPDATE happiness SET corruption      = NULL WHERE corruption      = '';
UPDATE happiness SET positive_affect = NULL WHERE positive_affect = '';
UPDATE happiness SET negative_affect = NULL WHERE negative_affect = '';


-- Step 5: Checked how values are stored. Only REAL and NULL should remain.
SELECT typeof(log_gdp) AS stored_as, COUNT(*) AS rows
FROM happiness
GROUP BY typeof(log_gdp);
-- Result: log_gdp 2,335 real, 28 null. corruption 2,238 real, 125 null.


-- Step 5b: "Türkiye" contains a special character that is hard to type in
-- queries. Renamed it. LIKE with % matches the name whatever that letter is.
UPDATE happiness SET country = 'Turkiye' WHERE country LIKE 'T%rkiye';


-- =====================================================
-- Step 6: Region lookup table
-- Imported a country list with UN regions and subregions as a table
-- called "region" (country, alpha2, alpha3, region, subregion).
-- Source: https://github.com/prasertcbs/basic-dataset/blob/master/country_region.csv
--   (ISO country codes with UN M49 regions and subregions)
-- Goal: every country in happiness gets a subregion.
-- =====================================================

-- 6a. Duplicates check (should return nothing)
SELECT country, COUNT(*) AS times
FROM region
GROUP BY country
HAVING COUNT(*) > 1;
-- Result: 0 rows, no country listed twice.

-- 6b. Countries in happiness with no match in region
SELECT DISTINCT h.country
FROM happiness AS h
LEFT JOIN region AS r
       ON h.country = r.country
WHERE r.region IS NULL;
-- Result before the fix: 23 countries, mostly spelling differences
-- (e.g. "United States" vs "United States of America"), plus Kosovo and
-- Somaliland, which are not in the UN list.

-- 6c. Clear Somaliland and Kosovo first, so 6e can't create duplicates.
-- (INSERT adds a new row every time it runs. On the first try Somaliland
-- was added twice, and not all changes were saved.)
DELETE FROM region WHERE country IN ('Somaliland region', 'Kosovo');

-- 6d. Rename region-table countries to match the happiness spellings.
-- Safe to rerun: a rename that already happened affects 0 rows.
-- In 'Lao People''s', the apostrophe is written twice so SQL doesn't read it
-- as the end of the text.
UPDATE region SET country = 'Bolivia'                   WHERE country = 'Bolivia (Plurinational State of)';
UPDATE region SET country = 'Congo (Brazzaville)'       WHERE country = 'Congo';
UPDATE region SET country = 'Congo (Kinshasa)'          WHERE country = 'Congo (Democratic Republic of the)';
UPDATE region SET country = 'Ivory Coast'               WHERE country LIKE 'C%te d%Ivoire';
UPDATE region SET country = 'Hong Kong S.A.R. of China' WHERE country = 'Hong Kong';
UPDATE region SET country = 'Iran'                      WHERE country = 'Iran (Islamic Republic of)';
UPDATE region SET country = 'South Korea'               WHERE country = 'Korea (Republic of)';
UPDATE region SET country = 'Laos'                      WHERE country = 'Lao People''s Democratic Republic';
UPDATE region SET country = 'North Macedonia'           WHERE country = 'Macedonia (the former Yugoslav Republic of)';
UPDATE region SET country = 'Moldova'                   WHERE country = 'Moldova (Republic of)';
UPDATE region SET country = 'State of Palestine'        WHERE country = 'Palestine, State of';
UPDATE region SET country = 'Russia'                    WHERE country = 'Russian Federation';
UPDATE region SET country = 'Eswatini'                  WHERE country = 'Swaziland';
UPDATE region SET country = 'Syria'                     WHERE country = 'Syrian Arab Republic';
UPDATE region SET country = 'Taiwan Province of China'  WHERE country = 'Taiwan, Province of China';
UPDATE region SET country = 'Tanzania'                  WHERE country = 'Tanzania, United Republic of';
UPDATE region SET country = 'Turkiye'                   WHERE country = 'Turkey';
UPDATE region SET country = 'United Kingdom'            WHERE country = 'United Kingdom of Great Britain and Northern Ireland';
UPDATE region SET country = 'United States'             WHERE country = 'United States of America';
UPDATE region SET country = 'Venezuela'                 WHERE country = 'Venezuela (Bolivarian Republic of)';
UPDATE region SET country = 'Vietnam'                   WHERE country = 'Viet Nam';

-- 6e. Add the two places missing from the UN list.
-- Kosovo goes in Southern Europe, the same group as Serbia and North Macedonia.
-- Somaliland goes in Sub-Saharan Africa, like Somalia.
INSERT INTO region (country, region, subregion) VALUES ('Kosovo', 'Europe', 'Southern Europe');
INSERT INTO region (country, region, subregion) VALUES ('Somaliland region', 'Africa', 'Sub-Saharan Africa');

-- 6f. Final check: reran 6a (duplicates) and 6b (unmatched).
-- Result: 6a 0 rows, 6b 0 rows. All 165 countries have a subregion.
