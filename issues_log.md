# Issues log: World Happiness Analysis (SQL)

Problems I found in the data or in my own method, how I noticed them, what I did, and how I checked the fix. Code for each step is in `01_cleaning.sql` (data fixes) and `02_analysis.sql` (method decisions).

## 1. Data problems

| # | Problem | How I found it | Fix | Check |
|---|---------|----------------|-----|-------|
| 1 | Column names had spaces and capitals (e.g. "Log GDP per capita"), so every query needed quotes | First look at the table | Renamed all columns to short names (`log_gdp`, `social_support`…) | Queries run without quotes |
| 2 | `log_gdp` and `generosity` were imported as text, and empty cells were stored as `''` instead of missing (NULL) | `typeof()` check on each column | Changed the column type to REAL, set `''` to NULL | `typeof()` now shows only `real` and `null` (log_gdp: 28 missing, corruption: 125) |
| 3 | "Türkiye" has a special character that is hard to type in queries | Searching for the country | Renamed it to "Turkiye", using `LIKE 'T%rkiye'` to match the original | Country found by name |
| 4 | 23 countries had no match in the region file because of different spellings ("Russian Federation" vs "Russia") | `LEFT JOIN` + `WHERE r.region IS NULL` | 21 renames in the region table, plus 2 places added that aren't in the UN list (Kosovo, Somaliland) | Unmatched check: 23 → 0 countries |
| 5 | Somaliland was inserted twice, and some changes were lost when the program closed | Duplicates check (`GROUP BY … HAVING COUNT(*) > 1`) and a lookup of the fixed countries | Rewrote the step so it deletes first, then renames, then inserts. The script now gives the same result every time it's run | Duplicates: 0. Unmatched: 0 |

## 2. Method decisions

| # | Problem | How I found it | Fix | Check |
|---|---------|----------------|-----|-------|
| 6 | The number of countries surveyed changes a lot by year (27 in 2005, 146 in 2011) | Count of countries per year | Chose 2008 as the start year (110 countries), and the crisis years by how many countries have all of them (84 and 111) | Coverage stated in each question |
| 7 | Countries with extreme scores tend to move back towards the average by chance (regression to the mean), which could explain "countries are moving closer together" | Q4 results | Repeated Q4 with 3-year averages and with a calm period without crises (Q4.1 A and B) | Same direction in all three versions |
| 8 | Western Europe had only 1 of 7 countries in the financial-crisis comparison | Sanity check on the number of countries per subregion, then a check of which years each country has | Used 2-year windows instead of exact years (Q6.1 B) | 84 → 114 countries. Western Europe 1 → 6. Large regions gave the same direction in both versions |
| 9 | Southern Asia seemed to fall after COVID, but it is a small group (7 countries) | Result looked odd next to its earlier behaviour | Recalculated the average without Afghanistan and Sri Lanka, then looked at all 7 countries one by one | Without the two, the average was flat (−0.01), but only because Bangladesh (−0.94) and India (+0.41) cancelled out. 3 countries fell sharply and 4 rose, so there is no regional pattern |
| 10 | The fallers' average freedom change was driven by one country (Afghanistan, −0.49) | Looking at the 16 fallers one by one (Q7 check A) | Counted the share of countries where each factor improved, not only the average change (Q7 check B) | Pattern holds: freedom improved in 97% of risers vs 36% of fallers |
| 11 | My first count counted missing values as "not improved", and the groups had different sizes (34, 52, 16) | Reviewing the query logic | Used the average of 1/0 with NULL for missing values, which gives a percentage | Fallers' freedom: 31% → 36% on the correct base |

## 3. Dashboard (Tableau)

| # | Problem | How I found it | Fix | Check |
|---|---------|----------------|-----|-------|
| 12 | Tableau's map couldn't place one country: the data calls it "Taiwan Province of China", but Tableau's map only knows "Taiwan" | The "1 unknown" indicator on the world map | Matched it to Taiwan with *Edit Locations* | 0 unknown countries on the map |

## 4. Limitations (can't be fixed with this data)

- **2020 survey change:** in many countries, interviews moved from face to face to phone, which may change who was reached. 2020 results are treated with caution.
- **Overlapping events:** the "after COVID" years (2022–23) also include high inflation and the war in Ukraine, so later falls can't be blamed on COVID alone.
- **Same-survey bias:** happiness, freedom and social support come from the same survey answers, so they may move together partly because of people's mood.
- **GDP is a limited measure:** it misses inflation, inequality and unemployment. Ireland's GDP is inflated by multinational company accounting.
- **Correlation, not cause:** the data shows what changed together, not what caused what.
- **Small groups:** several subregions have only 1–3 countries, and the "big fall" group has 16. Results for these are examples, not proof.

## 5. Tool lessons (SQLite / DB Browser)

- **Two kinds of saving:** *Write Changes* saves the data. Saving the SQL file saves the code. One doesn't do the other.
- **INSERT is not safe to rerun:** it adds a new row every time. UPDATE is safe, because a rename that already happened matches nothing.
- **An UPDATE that matches nothing gives no error:** it just reports 0 rows affected, so always read the message after a change.
- **Run blocks by highlighting them:** *Execute current line* (Shift+F5) runs only one statement. Highlighting a block and pressing F5 runs exactly that block, top to bottom.
- **No semicolons inside comments:** DB Browser can treat `;` in a comment as the end of a statement, which breaks the next query.
- **Apostrophes inside text are written twice:** `'Lao People''s Democratic Republic'`.

## README ideas

- The origin of a crisis isn't necessarily where it hurts most (Q6.1 B: Southern Europe, not Western Europe or Northern America, fell most and stayed lower).
- Averages over small groups can mislead: Southern Asia's post-COVID "fall" came from 3 of its 7 countries, while the other 4 rose (Q6.2 check).
- Happiness changes since 2008 went with freedom and social support more than income: 73% of countries whose happiness fell still got richer, but social support fell in 14 of 16 of them (Q7).
