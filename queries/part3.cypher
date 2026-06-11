// Запит 1. Знайти всі фільми жанру «Thriller» із середнім рейтингом вище 4.0:
MATCH (:Genre {name: 'Thriller'})<-[:HAS_GENRE]-(m:Movie)<-[r:RATED]-()
WITH m, avg(r.rating) AS avgRating
WHERE avgRating > 4.0
RETURN m.title, avgRating
ORDER BY avgRating DESC;

// Запит 2. Знайти користувачів, які поставили оцінку 5 більш ніж 50 фільмам:
MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.rating = 5
WITH u, count(m) AS totalRatings
WHERE totalRatings > 50
RETURN u.userId, totalRatings
ORDER BY totalRatings DESC;

// Запит 3. Знайти фільми, які обидва користувачі (наприклад, userId=1 і userId=2) оцінили високо (рейтинг ≥ 4):
MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)
MATCH (u2:User {userId: 2})-[r2:RATED]->(m)
WHERE r1.rating >= 4.0 AND r2.rating >= 4.0 
RETURN m.title AS Movie, 
       r1.rating AS User1_Rating, 
       r2.rating AS User2_Rating
ORDER BY m.title;

// Запит 4. Знайти жанри, чиї фільми стабільно отримують високі оцінки — середній рейтинг і кількість оцінок:
MATCH (g:Genre)<-[:HAS_GENRE]-(m:Movie)<-[r:RATED]-()
WITH g.name AS genreName, 
     avg(r.rating) AS avgRating, 
     count(r) AS ratingsAmount
WHERE avgRating > 4.0
RETURN genreName, ratingsAmount, avgRating
ORDER BY avgRating DESC;

// Запит 5. Рекомендація «користувачі зі схожими смаками також дивилися»: для заданого користувача знайти фільми, які він ще не дивився, але високо оцінили користувачі з подібними смаками:
MATCH (me:User {userId: 1})-[:RATED]->(:Movie)<-[:RATED]-(similar:User)
MATCH (similar)-[r:RATED]->(rec:Movie)
WHERE r.rating >= 4.0 
AND NOT (me)-[:RATED]->(rec)
RETURN rec.title AS Movie, 
       count(DISTINCT similar) AS Recommended_By
ORDER BY Recommended_By DESC
LIMIT 10;

// Запит 6. Знайти найкоротший ланцюжок зв’язку між двома користувачами через спільні фільми:
MATCH (a:User {userId: 5}), (b:User {userId: 11})
MATCH path = shortestPath((a)-[:RATED*]-(b))
RETURN path, length(path) AS hops;