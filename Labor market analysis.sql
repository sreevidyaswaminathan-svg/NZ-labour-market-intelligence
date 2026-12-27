CREATE TABLE hlfs_statistics (
    series_id VARCHAR(30) NOT NULL,
    quarter VARCHAR(7) NOT NULL,
    sex VARCHAR(30),
    metric VARCHAR(100),
    value NUMERIC(15, 4),
    unit VARCHAR(20),
    magnitude INTEGER,
    status VARCHAR(20),
    PRIMARY KEY (series_id, quarter)
);

SELECT *
FROM public.hlfs_statistics
LIMIT 10;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT series_id) AS total_series,
    COUNT(DISTINCT quarter) AS total_quarters,
    COUNT(DISTINCT metric) AS total_metrics,
    COUNT(*) - COUNT(value) AS missing_values,
    MIN(quarter) AS start_period,
    MAX(quarter) AS end_period
FROM public.hlfs_statistics;

SELECT
    series_id,
    quarter,
    COUNT(*) AS duplicate_count
FROM public.hlfs_statistics
GROUP BY series_id, quarter
HAVING COUNT(*) > 1;

SELECT
    quarter,
    metric,
    value,
    unit
FROM public.hlfs_statistics
WHERE quarter = '2026.09'
    AND sex = 'Total Both Sexes'
    AND unit = 'Percent'
ORDER BY metric;

WITH labour_trends AS (
    SELECT
        quarter,
        metric,
        value,
        LAG(value, 1) OVER (
            PARTITION BY series_id
            ORDER BY quarter
        ) AS previous_quarter,
        LAG(value, 4) OVER (
            PARTITION BY series_id
            ORDER BY quarter
        ) AS previous_year
    FROM public.hlfs_statistics
    WHERE sex = 'Total Both Sexes'
        AND unit = 'Percent'
)
SELECT
    quarter,
    metric,
    value AS current_rate,
    previous_quarter,
    previous_year,
    ROUND(value - previous_quarter, 2) AS quarterly_change_pp,
    ROUND(value - previous_year, 2) AS annual_change_pp
FROM labour_trends
WHERE quarter = '2026.09'
ORDER BY metric;

WITH gender_rates AS (
    SELECT
        quarter,
        metric,
        MAX(CASE
            WHEN sex = 'Male' THEN value
        END) AS male_rate,
        MAX(CASE
            WHEN sex = 'Female' THEN value
        END) AS female_rate
    FROM public.hlfs_statistics
    WHERE unit = 'Percent'
        AND sex IN ('Male', 'Female')
    GROUP BY quarter, metric
)
SELECT
    quarter,
    metric,
    male_rate,
    female_rate,
    ROUND(female_rate - male_rate, 2) AS gap_pp
FROM gender_rates
WHERE quarter = '2026.09'
ORDER BY metric;

WITH gender_gaps AS (
    SELECT
        quarter,
        metric,
        MAX(CASE WHEN sex = 'Female'
            THEN value END) -
        MAX(CASE WHEN sex = 'Male'
            THEN value END) AS gap_pp
    FROM public.hlfs_statistics
    WHERE unit = 'Percent'
        AND sex IN ('Male', 'Female')
        AND quarter IN ('2015.03', '2026.09')
    GROUP BY quarter, metric
),
gap_comparison AS (
    SELECT
        metric,
        MAX(CASE WHEN quarter = '2015.03'
            THEN gap_pp END) AS gap_2015,
        MAX(CASE WHEN quarter = '2026.09'
            THEN gap_pp END) AS gap_2026
    FROM gender_gaps
    GROUP BY metric
)
SELECT
    metric,
    gap_2015,
    gap_2026,
    ROUND(
        ABS(gap_2015) - ABS(gap_2026), 2
    ) AS gap_reduction_pp
FROM gap_comparison
ORDER BY gap_reduction_pp DESC;

SELECT
    quarter,
    value AS unemployment_rate,
    RANK() OVER (
        ORDER BY value DESC
    ) AS unemployment_rank
FROM public.hlfs_statistics
WHERE metric = 'Unemployment Rate'
    AND sex = 'Total Both Sexes'
    AND unit = 'Percent'
ORDER BY unemployment_rank, quarter;

WITH ranked_quarters AS (
    SELECT
        quarter,
        value AS unemployment_rate,
        DENSE_RANK() OVER (
            ORDER BY value ASC
        ) AS low_unemployment_rank
    FROM public.hlfs_statistics
    WHERE metric = 'Unemployment Rate'
        AND sex = 'Total Both Sexes'
        AND unit = 'Percent'
)
SELECT *
FROM ranked_quarters
WHERE low_unemployment_rank <= 5
ORDER BY low_unemployment_rank, quarter;


SELECT
    quarter,
    value AS unemployment_rate,
    RANK() OVER (
        ORDER BY value DESC
    ) AS rank_position,
    DENSE_RANK() OVER (
        ORDER BY value DESC
    ) AS dense_rank_position,
    ROW_NUMBER() OVER (
        ORDER BY value DESC, quarter
    ) AS row_position
FROM public.hlfs_statistics
WHERE metric = 'Unemployment Rate'
    AND sex = 'Total Both Sexes'
    AND unit = 'Percent'
ORDER BY row_position;

SELECT
    quarter,
    value AS unemployment_rate,
    CASE
        WHEN COUNT(value) OVER (
            ORDER BY quarter
            ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
        ) = 4
        THEN ROUND(
            AVG(value) OVER (
                ORDER BY quarter
                ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
            ), 2
        )
    END AS moving_average_4q
FROM public.hlfs_statistics
WHERE metric = 'Unemployment Rate'
    AND sex = 'Total Both Sexes'
    AND unit = 'Percent'
ORDER BY quarter;

SELECT
    quarter,
    metric,
    value AS actual_rate,
    CASE
        WHEN COUNT(value) OVER (
            PARTITION BY series_id
            ORDER BY quarter
            ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
        ) = 4
        THEN ROUND(
            AVG(value) OVER (
                PARTITION BY series_id
                ORDER BY quarter
                ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
            ), 2
        )
    END AS moving_average_4q
FROM public.hlfs_statistics
WHERE sex = 'Total Both Sexes'
    AND unit = 'Percent'
ORDER BY metric, quarter;

WITH moving_trends AS (
    SELECT
        quarter,
        metric,
        value AS actual_rate,
        CASE
            WHEN COUNT(value) OVER w = 4
            THEN ROUND(AVG(value) OVER w, 2)
        END AS moving_average_4q
    FROM public.hlfs_statistics
    WHERE sex = 'Total Both Sexes'
        AND unit = 'Percent'
    WINDOW w AS (
        PARTITION BY series_id
        ORDER BY quarter
        ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
    )
)
SELECT
    quarter,
    metric,
    actual_rate,
    moving_average_4q,
    ROUND(actual_rate - moving_average_4q, 2)
        AS deviation_pp,
    CASE
        WHEN moving_average_4q IS NULL
            THEN 'Insufficient history'
        WHEN actual_rate > moving_average_4q
            THEN 'Above moving average'
        WHEN actual_rate < moving_average_4q
            THEN 'Below moving average'
        ELSE 'Equal to moving average'
    END AS trend_status
FROM moving_trends
WHERE quarter = '2026.09'
ORDER BY metric;

CREATE OR REPLACE VIEW public.vw_labour_moving_average AS
SELECT
    quarter,
    metric,
    value AS actual_rate,
    CASE
        WHEN COUNT(value) OVER w = 4
        THEN ROUND(AVG(value) OVER w, 2)
    END AS moving_average_4q
FROM public.hlfs_statistics
WHERE sex = 'Total Both Sexes'
    AND unit = 'Percent'
WINDOW w AS (
    PARTITION BY series_id
    ORDER BY quarter
    ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
);

SELECT *
FROM public.vw_labour_moving_average
WHERE quarter = '2026.09';

CREATE OR REPLACE VIEW public.vw_national_kpis AS
SELECT
    series_id,
    quarter,
    TO_DATE(quarter || '.01', 'YYYY.MM.DD') 
        AS quarter_date,
    metric,
    value AS rate
FROM public.hlfs_statistics
WHERE sex = 'Total Both Sexes'
    AND unit = 'Percent';

	SELECT *
FROM public.vw_national_kpis
WHERE quarter = '2026.09';


CREATE OR REPLACE VIEW public.vw_labour_changes AS
WITH trends AS (
    SELECT
        quarter,
        quarter_date,
        metric,
        rate,
        LAG(rate, 1) OVER w AS previous_quarter,
        LAG(rate, 4) OVER w AS previous_year
    FROM public.vw_national_kpis
    WINDOW w AS (
        PARTITION BY series_id
        ORDER BY quarter
    )
)
SELECT
    *,
    ROUND(rate - previous_quarter, 2)
        AS quarterly_change_pp,
    ROUND(rate - previous_year, 2)
        AS annual_change_pp
FROM trends;

SELECT *
FROM public.vw_labour_changes
WHERE quarter = '2026.09';

CREATE OR REPLACE VIEW public.vw_gender_gaps AS
WITH gender_rates AS (
    SELECT
        quarter,
        metric,
        MAX(CASE WHEN sex = 'Male'
            THEN value END) AS male_rate,
        MAX(CASE WHEN sex = 'Female'
            THEN value END) AS female_rate
    FROM public.hlfs_statistics
    WHERE unit = 'Percent'
        AND sex IN ('Male', 'Female')
    GROUP BY quarter, metric
)
SELECT
    quarter,
    TO_DATE(quarter || '.01', 'YYYY.MM.DD')
        AS quarter_date,
    metric,
    male_rate,
    female_rate,
    ROUND(female_rate - male_rate, 2) AS gap_pp
FROM gender_rates;

SELECT *
FROM public.vw_gender_gaps
WHERE quarter = '2026.09';

CREATE OR REPLACE VIEW public.vw_unemployment_rankings AS
SELECT
    quarter,
    quarter_date,
    rate AS unemployment_rate,
    RANK() OVER (
        ORDER BY rate DESC
    ) AS highest_rank,
    DENSE_RANK() OVER (
        ORDER BY rate ASC
    ) AS lowest_rank
FROM public.vw_national_kpis
WHERE metric = 'Unemployment Rate';

SELECT *
FROM public.vw_unemployment_rankings
WHERE highest_rank <= 5
ORDER BY highest_rank, quarter;

CREATE OR REPLACE VIEW public.vw_labour_counts AS
SELECT
    quarter,
    TO_DATE(quarter || '.01', 'YYYY.MM.DD')
        AS quarter_date,
    sex,
    metric,
    value AS reported_value,
    magnitude,
    value * POWER(10::numeric, magnitude)
        AS actual_count
FROM public.hlfs_statistics
WHERE unit = 'Number';

SELECT *
FROM public.vw_labour_counts
WHERE quarter = '2026.09'
    AND sex = 'Total Both Sexes'
    AND metric = 'Persons Employed in Labour Force';

SELECT table_name
FROM information_schema.views
WHERE table_schema = 'public'
    AND table_name LIKE 'vw_%'
ORDER BY table_name;


SELECT 'National KPIs' AS view_name,
       COUNT(*) AS total_rows
FROM public.vw_national_kpis

UNION ALL

SELECT 'Labour Changes', COUNT(*)
FROM public.vw_labour_changes

UNION ALL

SELECT 'Gender Gaps', COUNT(*)
FROM public.vw_gender_gaps

UNION ALL

SELECT 'Moving Average', COUNT(*)
FROM public.vw_labour_moving_average

UNION ALL

SELECT 'Unemployment Rankings', COUNT(*)
FROM public.vw_unemployment_rankings

UNION ALL

SELECT 'Labour Counts', COUNT(*)
FROM public.vw_labour_counts;

EXPLAIN ANALYZE
SELECT *
FROM public.hlfs_statistics
WHERE series_id = 'HLFQ.S1F3S'
    AND quarter = '2026.09';