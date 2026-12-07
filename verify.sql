SELECT COUNT(*) AS total_skus FROM skus;

SELECT COUNT(*) AS total_weeks FROM calendar_weeks;

SELECT COUNT(*) AS total_sales_rows FROM weekly_sales;

SELECT COUNT(*) AS total_committed_orders FROM committed_orders;

SELECT season, COUNT(*) AS week_count
FROM calendar_weeks
GROUP BY season;