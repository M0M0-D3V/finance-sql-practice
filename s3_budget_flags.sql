USE finance_practice;

WITH monthly_spend AS (
	WITH monthly AS (
		SELECT dept, month, SUM(amount) AS spend
		FROM gl_entries g
		GROUP BY dept, month
	)
	SELECT dept, month, spend,
		LAG(spend) OVER (PARTITION BY dept ORDER BY month) AS prev_spend,
		spend - LAG(spend) OVER (PARTITION BY dept ORDER BY month) AS change_amt,
		SUM(spend) OVER (PARTITION BY dept ORDER BY month) AS running_total
	FROM monthly
),
monthly_budget AS (
SELECT dept, month, SUM(budgeted_amount) AS budget
FROM budget
GROUP BY dept, month
)
SELECT s.dept, s.month, s.spend, b.budget,
	s.spend - b.budget AS variance,
	CASE WHEN s.spend > b.budget THEN 'OVER' ELSE 'ok' END AS flag
    
FROM monthly_spend s
JOIN monthly_budget b
ON s.dept = b.dept AND s.month = b.month;