
-- 04_PLAN.SQL

-- 1. SKU-level stocking plan

WITH pre_festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS pre_festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),
festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
),
sku_uplifts AS (
    SELECT
        p.sku_id,
        f.festive_avg / p.pre_festive_avg AS sku_uplift
    FROM pre_festive p
    JOIN festive f
        ON p.sku_id = f.sku_id
),
category_uplifts AS (
    SELECT
        s.category,
        AVG(u.sku_uplift) AS category_uplift
    FROM sku_uplifts u
    JOIN skus s
        ON u.sku_id = s.sku_id
    GROUP BY s.category
),
current_baseline AS (
    SELECT
        sku_id,
        COUNT(*) AS clean_weeks,
        AVG(units_sold) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
      AND stockout_days = 0
    GROUP BY sku_id
)
SELECT
    s.sku_id,
    s.sku_name,
    s.category,
    COALESCE(b.clean_weeks, 0) AS clean_weeks,
    ROUND(b.baseline_units, 2) AS baseline_units,
    ROUND(c.category_uplift, 4) AS category_uplift,
    ROUND(b.baseline_units * c.category_uplift, 0)
        AS planned_weekly_units,
    o.committed_weekly_units
FROM skus s
LEFT JOIN current_baseline b
    ON s.sku_id = b.sku_id
LEFT JOIN category_uplifts c
    ON s.category = c.category
LEFT JOIN committed_orders o
    ON s.sku_id = o.sku_id
WHERE s.sku_id <= 20
ORDER BY s.sku_id;


-- 2. Focus Weeks export: clean observations for the Focus List

WITH festive_sales AS (
    SELECT
        s.sku_id,
        SUM(w.units_sold) AS festive_units
    FROM weekly_sales w
    JOIN skus s ON w.sku_id = s.sku_id
    WHERE w.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id
),
ranked AS (
    SELECT
        s.sku_id,
        s.category,
        ROW_NUMBER() OVER (
            PARTITION BY s.category
            ORDER BY f.festive_units DESC
        ) AS category_rank
    FROM skus s
    JOIN festive_sales f ON s.sku_id = f.sku_id
)
SELECT
    w.week_no,
    s.sku_id,
    s.sku_name,
    s.category,
    w.units_sold
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN ranked r ON s.sku_id = r.sku_id
WHERE r.category_rank <= 2
  AND w.week_no BETWEEN 77 AND 88
  AND w.stockout_days = 0
ORDER BY s.sku_id, w.week_no;


-- 3. Category uplift without clean-week filtering (comparison)

WITH pre_festive AS (
    SELECT sku_id, AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
festive AS (
    SELECT sku_id, AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),
sku_uplifts AS (
    SELECT
        p.sku_id,
        f.festive_avg / p.pre_avg AS sku_uplift
    FROM pre_festive p
    JOIN festive f ON p.sku_id = f.sku_id
)
SELECT
    s.category,
    ROUND(AVG(u.sku_uplift), 4) AS category_uplift_all_weeks
FROM sku_uplifts u
JOIN skus s ON u.sku_id = s.sku_id
GROUP BY s.category
ORDER BY s.category;
