USE finance_practice;

WITH spend AS (
	SELECT dept, vendor, SUM(amount) AS total
    FROM gl_entries
    GROUP BY dept, vendor
),
ranked AS (
	SELECT *, ROW_NUMBER() OVER (PARTITION BY dept ORDER BY total DESC) AS rn
    FROM spend
)
SELECT * FROM ranked WHERE rn <= 3;