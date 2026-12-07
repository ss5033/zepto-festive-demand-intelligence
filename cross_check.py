
import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----

# Load the joined rows once
rows = fetch_rows("""
SELECT w.week_no, w.sku_id, s.category, w.units_sold,
       w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
""")

failures = 0
lines = []


# Functions
def clean_values(rows, sku_id, first_week, last_week):
    values = []
    for row in rows:
        if (row["sku_id"] == sku_id
                and first_week <= row["week_no"] <= last_week
                and row["stockout_days"] == 0):
            values.append(row["units_sold"])
    return values


def mean_of(values):
    return sum(values) / len(values)


# Build distinct SKU ids and SKU-to-category dictionary
sku_ids = []
sku_category = {}

for row in rows:
    if row["sku_id"] not in sku_ids:
        sku_ids.append(row["sku_id"])
    sku_category[row["sku_id"]] = row["category"]

sku_ids.sort()


# 1. Baseline cross-check
sql_baselines = fetch_rows("""
SELECT sku_id, ROUND(AVG(units_sold), 2) AS b
FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88
  AND stockout_days = 0
GROUP BY sku_id
""")

sql_baseline_lookup = {}
for item in sql_baselines:
    sql_baseline_lookup[item["sku_id"]] = item["b"]

for sku_id in sku_ids:
    values = clean_values(rows, sku_id, 77, 88)
    py_baseline = round(mean_of(values), 2)
    sql_baseline = sql_baseline_lookup.get(sku_id)

    if py_baseline == sql_baseline:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1

    lines.append(
        f"SKU {sku_id} | clean weeks {len(values)} "
        f"| baseline {py_baseline} | SQL {sql_baseline} | {status}"
    )


# 2. Stock-out incidence using loops and dictionaries
season_total = {}
season_stockouts = {}

for row in rows:
    season = row["season"]

    if season not in season_total:
        season_total[season] = 0
        season_stockouts[season] = 0

    season_total[season] += 1

    if row["stockout_days"] > 0:
        season_stockouts[season] += 1

python_incidence = {}

for season in season_total:
    incidence_pct = round(
        season_stockouts[season] / season_total[season] * 100, 2
    )
    python_incidence[season] = incidence_pct

# Compare with Part A Task 4(c) results
expected_incidence = {
    "Festive": 22.50,
    "Regular": 6.01
}

for season in sorted(python_incidence):
    incidence_pct = python_incidence[season]

    if incidence_pct == expected_incidence[season]:
        pass
    else:
        failures += 1

    lines.append(
        f"{season} | stock-out incidence {incidence_pct}%"
    )


# 3. Category uplift using Python calculations
category_uplifts = {}

for sku_id in sku_ids:
    pre_values = clean_values(rows, sku_id, 25, 36)
    festive_values = clean_values(rows, sku_id, 37, 40)

    if len(pre_values) > 0 and len(festive_values) > 0:
        pre_mean = mean_of(pre_values)
        festive_mean = mean_of(festive_values)

        sku_uplift = festive_mean / pre_mean
        category = sku_category[sku_id]

        if category not in category_uplifts:
            category_uplifts[category] = []

        category_uplifts[category].append(sku_uplift)


python_category_uplifts = {}

for category in category_uplifts:
    python_category_uplifts[category] = mean_of(
        category_uplifts[category]
    )


sql_category_uplifts = fetch_rows("""
WITH bp AS (
    SELECT sku_id, AVG(units_sold) AS a
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),
fp AS (
    SELECT sku_id, AVG(units_sold) AS a
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
)
SELECT s.category, AVG(fp.a / bp.a) AS u
FROM skus s
JOIN bp ON s.sku_id = bp.sku_id
JOIN fp ON s.sku_id = fp.sku_id
GROUP BY s.category
""")

sql_category_lookup = {}

for item in sql_category_uplifts:
    sql_category_lookup[item["category"]] = item["u"]

for category in sorted(python_category_uplifts):
    py_value = python_category_uplifts[category]
    sql_value = sql_category_lookup[category]

    if abs(py_value - sql_value) < 0.0001:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1

    lines.append(
        f"{category} | uplift {py_value:.4f} "
        f"| SQL {sql_value:.4f} | {status}"
    )


# Final result
if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")

print("\n".join(lines))
