// Крок 1. Знайдіть вузли з аномально великою кількістю ребер:
MATCH (n)
WITH n, COUNT{(n)--()} AS connectionAmount
WHERE connectionAmount > 3000
RETURN labels(n), n.title,n.genres ,connectionAmount
ORDER BY connectionAmount DESC
LIMIT 20
