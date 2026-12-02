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
budget_split AS (
  SELECT dept, month,
    SUM(CASE WHEN category = 'opex' THEN budgeted_amount ELSE 0 END) AS opex_budget,
    SUM(CASE WHEN category = 'capex' THEN budgeted_amount ELSE 0 END) AS capex_budget,
    SUM(budgeted_amount) AS total_budget
  FROM budget
  GROUP BY dept, month
)
SELECT s.dept, s.month, s.spend,
  b.opex_budget, b.capex_budget, b.total_budget,
  s.spend - b.total_budget AS variance_dollars,
  ROUND((s.spend - b.total_budget) / b.total_budget * 100, 1) AS variance_pct
FROM monthly_spend s
LEFT JOIN budget_split b
  ON s.dept = b.dept AND s.month = b.month
ORDER BY s.dept, s.month;