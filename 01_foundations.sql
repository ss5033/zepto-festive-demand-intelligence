
-- 01_FOUNDATIONS.SQL

-- 1. WHERE: Find all SKUs in Pooja & Decor
SELECT *
FROM skus
WHERE category = 'Pooja & Decor';

-- 2. DISTINCT: Display unique categories
SELECT DISTINCT category
FROM skus;

-- 3. ORDER BY and LIMIT: Three highest-priced SKUs
SELECT sku_id, sku_name, unit_price_inr
FROM skus
ORDER BY unit_price_inr DESC
LIMIT 3;

-- 4. IN: Select two specified categories
SELECT sku_id, sku_name, category
FROM skus
WHERE category IN ('Sweets & Mithai', 'Pooja & Decor');

-- 5. BETWEEN: Products priced from 100 to 300
SELECT sku_id, sku_name, unit_price_inr
FROM skus
WHERE unit_price_inr BETWEEN 100 AND 300;

-- 6. LIKE: Find SKU names containing Box
SELECT sku_id, sku_name
FROM skus
WHERE sku_name LIKE '%Box%';

-- 7. IS NULL: Find SKUs with missing lead time
SELECT sku_id, sku_name, lead_time_days
FROM skus
WHERE lead_time_days IS NULL;

-- 8. Alias and calculation: Calculate 18% tax
SELECT sku_id, sku_name,
       unit_price_inr,
       ROUND(unit_price_inr * 0.18, 2) AS tax_amount
FROM skus;
