SELECT g.account_code, COUNT(*) AS entries, SUM(g.amount) AS total
FROM gl_entries g
LEFT JOIN accounts a ON a.account_code = g.account_code
WHERE a.account_code IS NULL
GROUP BY g.account_code
ORDER BY total DESC;