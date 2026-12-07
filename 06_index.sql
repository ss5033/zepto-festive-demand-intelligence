
-- 06_INDEX.SQL

-- 1. Query plan before creating the index
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 13;

-- 2. Create an index on sku_id
CREATE INDEX IF NOT EXISTS idx_ws_sku
ON weekly_sales(sku_id);

-- 3. Query plan after creating the index
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 13;
