USE finance_practice;

WITH monthly AS (
	SELECT dept, month, SUM(amount) AS spend
	FROM gl_entries g
    GROUP BY dept, month
)
SELECT dept, month, spend,
	LAG(spend) OVER (PARTITION BY dept ORDER BY month) AS prev_spend,
    spend - LAG(spend) OVER (PARTITION BY dept ORDER BY month) AS change_amt,
    SUM(spend) OVER (PARTITION BY dept ORDER BY month) AS running_total
FROM monthly;