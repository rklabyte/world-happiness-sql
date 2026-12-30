# World Happiness Analysis (SQL + Tableau)

An analysis of World Happiness Report data (2005–2023, 165 countries) in SQLite. I looked at who became happier or less happy since 2008, how the 2008 financial crisis and COVID hit different parts of the world, and what changed alongside the biggest rises and falls.

For each question I wrote a prediction before running the query, then recorded the result, whether the prediction held, and the limits of the result.

**Interactive dashboard:** [World Happiness 2005–2023 on Tableau Public](https://public.tableau.com/app/profile/rugile.klabyte/viz/WorldHappiness20052023/Overview)

## Questions

| # | Question |
|---|----------|
| Q1 | Which countries were the happiest in 2023? |
| Q2 | How do Lithuania and France compare over time? |
| Q3 | Which countries changed the most between 2008 and 2023, and what changed in them? |
| Q4 | Are countries moving closer together? |
| Q5 | Which countries were hit hardest by the financial crisis and by COVID, and did they recover? |
| Q6 | Which world regions were hit hardest by each crisis, and when? |
| Q7 | When happiness rose or fell sharply, what else changed with it? |

## Key findings

1. **Countries have moved closer together.** The happiest countries of 2008 became less happy by 2023 (−0.26 on a 0–10 scale), while the others rose (+0.31 to +0.36). The pattern holds with 3-year averages and in a calm period without crises, so it isn't just chance.
2. **Lithuania caught up with France.** France was happier every year from 2006 to 2020. Lithuania rose from 5.07 in 2010 to tie with France in 2023 (6.55 vs 6.56).
3. **A crisis doesn't hurt most where it starts.** The financial crisis began in the US, but among large regions, Southern Europe fell most and was still below its pre-crisis level in 2012–13. Latin America became happier during the same years.
4. **COVID hit rich and poorer regions at different times.** Latin America and Western Asia fell in 2020–21 and then recovered. Rich Western regions were stable during COVID and fell afterwards (Western Europe −0.22, Northern America −0.24), at a time that also includes high inflation and the war in Ukraine.
5. **Freedom and social support went with happiness more than income.** Freedom improved in 97% of countries whose happiness rose sharply, but in only 36% of those whose happiness fell. Social support fell in 14 of the 16 biggest fallers, even though 73% of them got richer.

## Data

| Table | Source | Contents |
|-------|--------|----------|
| `happiness` | [World Happiness Report 2024 (yearly updated)](https://www.kaggle.com/datasets/jainaru/world-happiness-report-2024-yearly-updated) on Kaggle, file `World-happiness-report-updated_2024.csv`. Licence: CC0 (public domain). Original data: World Happiness Report, based on the Gallup World Poll | 2,363 rows, one per country per year (2005–2023): happiness score (0–10), log GDP per person, social support, healthy life expectancy, freedom, generosity, perceived corruption, positive and negative emotions |
| `region` | [`country_region.csv`](https://github.com/prasertcbs/basic-dataset/blob/master/country_region.csv) from the prasertcbs/basic-dataset repository on GitHub: a country list with ISO codes and UN (M49) regions and subregions | Country name, ISO codes, region, subregion |

The happiness score is the average answer to "imagine a ladder from 0 (worst possible life) to 10 (best possible life): where do you stand?" Freedom and social support are the share of people answering yes to a survey question (0–1).

## How the project is organised

| File | What it contains |
|------|------------------|
| `01_cleaning.sql` | Every change made to the data, with checks that prove each change worked |
| `02_analysis.sql` | All questions: prediction, query, result, finding and notes |
| `03_tableau_export.sql` | The views prepared for the Tableau dashboard: one detailed table (country × year, with regions) and one summary per crisis |
| `issues_log.md` | Every data problem and method decision: how I found it, what I did, how I checked it |

**To reproduce:** download both data files (the happiness CSV is public domain, so a copy is included in this repo; the region file is linked above), import them into DB Browser for SQLite as tables `happiness` and `region`, run `01_cleaning.sql` from top to bottom (step 3 is done in the Modify Table window), then run the queries in `02_analysis.sql`.

## Data issues and how I handled them

- **23 countries didn't match between the two tables** because of different spellings ("Russian Federation" vs "Russia"). I found them with a `LEFT JOIN` check, fixed the names, added 2 places missing from the UN list, and confirmed 0 unmatched countries.
- **A row was inserted twice** while fixing the region table. A duplicates check caught it, and I rewrote the cleaning step so it gives the same result every time it runs.
- **Many countries are missing some years.** In the financial-crisis comparison, only 1 of 7 Western European countries had all three chosen years. Using 2-year windows instead brought the comparison from 84 to 114 countries.
- **Small groups can mislead.** Southern Asia seemed to fall after COVID. Removing Afghanistan and Sri Lanka made the average flat, but looking at each country showed why: Bangladesh fell sharply while India rose, and the two cancelled out. In fact 3 of the 7 countries fell and 4 rose, so there was no regional pattern.
- **Possible chance effects.** "Countries moving closer together" could partly be regression to the mean, so I repeated the analysis with multi-year averages and a calm period. The result held.

The full list is in [issues_log.md](issues_log.md).

## Limitations

- The data shows what changed **together**, not what **caused** what.
- In 2020 many surveys moved from face-to-face to phone interviews, so 2020 results are less comparable.
- The years after COVID also include inflation and the war in Ukraine, so later falls can't be blamed on COVID alone.
- Happiness, freedom and social support come from the same survey answers, so they may move together partly because of mood.
- GDP misses inflation, inequality and unemployment.

## SQL used

`SELECT` / `WHERE` / `ORDER BY` / `LIMIT` · aggregates (`COUNT`, `AVG`, `MIN`, `MAX`, `ROUND`) · `GROUP BY` and `HAVING` · `CASE WHEN` for grouping, pivoting and counting · self-joins (comparing a country with itself in two years) · `LEFT JOIN` to find missing matches · common table expressions (`WITH`) · subqueries · `NULL` handling · data cleaning with `ALTER TABLE`, `UPDATE`, `INSERT` and `DELETE`

## Tools

SQLite · DB Browser for SQLite · Tableau Public
