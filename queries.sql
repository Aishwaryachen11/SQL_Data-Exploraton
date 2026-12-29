-- COVID-19 around the world, in SQL (DuckDB). Run everything with: python run.py
-- Table covid: one row per country per day. The total_ columns are running totals, and that matters in query 1.

-- 1. The trap: adding up running totals
-- total_deaths already includes every earlier day, so SUM() counts the same deaths again and again. Take the latest value instead.
SELECT location,
       SUM(total_deaths)::BIGINT AS wrong_sum_of_totals,
       MAX(total_deaths)::BIGINT AS right_latest_total,
       ROUND(SUM(total_deaths) / MAX(total_deaths)) AS times_too_high
FROM covid
WHERE location IN ('Canada', 'India', 'United States')
GROUP BY location
ORDER BY location;

-- 2. Deaths per million people, for countries with at least 10 million people
SELECT location,
       MAX(total_deaths)::BIGINT AS deaths,
       ROUND(MAX(total_deaths) / MAX(population) * 1e6)::INT AS deaths_per_million
FROM covid
GROUP BY location
HAVING MAX(population) >= 1e7
ORDER BY deaths_per_million DESC NULLS LAST
LIMIT 5;

-- 3. The same by continent: get each country's total first, then add the countries up
WITH country AS (
    SELECT continent, location, MAX(total_deaths) AS deaths, MAX(population) AS people
    FROM covid
    GROUP BY continent, location
)
SELECT continent,
       SUM(deaths)::BIGINT AS deaths,
       ROUND(SUM(deaths) / SUM(people) * 1e6)::INT AS deaths_per_million
FROM country
GROUP BY continent
ORDER BY deaths_per_million DESC;

-- 4. Doses are not people
-- Most people had more than one dose, so adding up doses gives a "vaccinated" share above 100%.
SELECT location,
       ROUND(100 * MAX(total_vaccinations) / MAX(population), 1) AS doses_per_100_people,
       ROUND(100 * MAX(people_vaccinated) / MAX(population), 1) AS percent_with_at_least_one_dose
FROM covid
WHERE location IN ('Canada', 'India', 'United States', 'Nigeria')
GROUP BY location
ORDER BY location;

-- 5. Canada's worst weeks for deaths in each year, with a 7-day average to smooth out reporting gaps
WITH smooth AS (
    SELECT date, AVG(new_deaths) OVER (ORDER BY date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS week_average
    FROM covid
    WHERE location = 'Canada'
), ranked AS (
    SELECT YEAR(date) AS year, date AS week_ending, week_average,
           ROW_NUMBER() OVER (PARTITION BY YEAR(date) ORDER BY week_average DESC, date) AS place
    FROM smooth
)
SELECT year, week_ending, ROUND(week_average, 1) AS deaths_per_day
FROM ranked
WHERE place = 1
ORDER BY year;
