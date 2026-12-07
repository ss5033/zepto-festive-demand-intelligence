
-- 03_RANKING_WINDOWS.SQL

-- 1. Focus List: Top 2 SKUs per category during festive weeks 37-40
WITH festive_sales AS (
    SELECT
        s.sku_id,
        s.sku_name,
        s.category,
        SUM(w.units_sold) AS festive_units
    FROM weekly_sales w
    JOIN skus s
        ON w.sku_id = s.sku_id
    WHERE w.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.sku_name, s.category
),
ranked_skus AS (
    SELECT
        sku_id,
        sku_name,
        category,
        festive_units,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY festive_units DESC
        ) AS category_rank
    FROM festive_sales
)
SELECT
    sku_id,
    sku_name,
    category,
    festive_units,
    category_rank
FROM ranked_skus
WHERE category_rank <= 2
ORDER BY category, category_rank;


-- 2. Running total: Sweets & Mithai, weeks 33-40
WITH weekly_category_sales AS (
    SELECT
        w.week_no,
        SUM(w.units_sold) AS weekly_units
    FROM weekly_sales w
    JOIN skus s
        ON w.sku_id = s.sku_id
    WHERE s.category = 'Sweets & Mithai'
      AND w.week_no BETWEEN 33 AND 40
    GROUP BY w.week_no
)
SELECT
    week_no,
    weekly_units,
    SUM(weekly_units) OVER (
        ORDER BY week_no
    ) AS running_units
FROM weekly_category_sales
ORDER BY week_no;
