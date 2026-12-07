
-- 02_AGGREGATION_JOINS.SQL

-- 1. INNER JOIN: Category-wise sales and stockout totals
SELECT
    s.category,
    SUM(w.units_sold) AS total_units,
    SUM(w.stockout_days) AS total_stockout_days
FROM weekly_sales w
INNER JOIN skus s
    ON w.sku_id = s.sku_id
GROUP BY s.category
HAVING SUM(w.units_sold) > 300000
ORDER BY total_units DESC;


-- 2. LEFT JOIN: Number of sales weeks for every SKU
SELECT
    s.sku_id,
    s.sku_name,
    COUNT(w.week_no) AS sku_weeks
FROM skus s
LEFT JOIN weekly_sales w
    ON s.sku_id = w.sku_id
GROUP BY s.sku_id, s.sku_name
ORDER BY s.sku_id;


-- 3. CTEs and JOIN: Stockout incidence by season
WITH season_totals AS (
    SELECT
        c.season,
        COUNT(*) AS total_sku_weeks
    FROM weekly_sales w
    JOIN calendar_weeks c
        ON w.week_no = c.week_no
    GROUP BY c.season
),
stockout_totals AS (
    SELECT
        c.season,
        COUNT(*) AS affected_sku_weeks
    FROM weekly_sales w
    JOIN calendar_weeks c
        ON w.week_no = c.week_no
    WHERE w.stockout_days > 0
    GROUP BY c.season
)
SELECT
    st.season,
    st.total_sku_weeks,
    COALESCE(so.affected_sku_weeks, 0) AS affected_sku_weeks,
    ROUND(
        COALESCE(so.affected_sku_weeks, 0) * 100.0
        / st.total_sku_weeks,
        2
    ) AS stockout_incidence_pct
FROM season_totals st
LEFT JOIN stockout_totals so
    ON st.season = so.season
ORDER BY st.season;
