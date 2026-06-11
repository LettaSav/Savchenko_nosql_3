// Create Index
CREATE CONSTRAINT user_id IF NOT EXISTS FOR (u:User) REQUIRE u.userId IS UNIQUE;
CREATE CONSTRAINT movie_id IF NOT EXISTS FOR (m:Movie) REQUIRE m.movieId IS UNIQUE;
CREATE CONSTRAINT genre_name IF NOT EXISTS FOR (g:Genre) REQUIRE g.name IS UNIQUE;

// Upload Users
LOAD CSV WITH HEADERS FROM 'file:///users.csv' AS row
MERGE (u:User {userId: toInteger(row.userId)})
SET u.gender = row.gender,
    u.age = toInteger(row.age),
    u.occupation = row.occupation;

// Upload Movies
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
WITH row, 
     // Парсимо рік з назви: "Toy Story (1995)" -> year = 1995
     CASE 
       WHEN row.title =~ '.*\\(\\d{4}\\)$' 
       THEN toInteger(substring(row.title, size(row.title) - 5, 4))
       ELSE null
     END AS year,
     // Очищуємо назву: "Toy Story (1995)" -> "Toy Story"
     CASE 
       WHEN row.title =~ '.*\\(\\d{4}\\)$' 
       THEN trim(substring(row.title, 0, size(row.title) - 6))
       ELSE row.title
     END AS cleanTitle
MERGE (m:Movie {movieId: toInteger(row.movieId)})
SET m.title = cleanTitle,  
    m.year = year,        
    m.genres = row.genres;

// Creation Genres
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
WITH toInteger(row.movieId) AS movieId, split(row.genres, '|') AS genreList
UNWIND genreList AS genreName
MERGE (g:Genre {name: genreName})
MERGE (m:Movie {movieId: movieId})
MERGE (m)-[:HAS_GENRE]->(g);

// Upload the scores
CALL apoc.periodic.iterate(
  "LOAD CSV WITH HEADERS FROM 'file:///ratings.csv' AS row RETURN row",
  "MATCH (u:User {userId: toInteger(row.userId)})
   MATCH (m:Movie {movieId: toInteger(row.movieId)})
   MERGE (u)-[r:RATED]->(m)
   SET r.rating = toFloat(row.rating), r.timestamp = toInteger(row.timestamp)",
  {batchSize: 10000, parallel: false}
);

// Check Results
MATCH (u:User) RETURN count(u) AS users;
MATCH (m:Movie) RETURN count(m) AS movies;
MATCH ()-[r:RATED]->() RETURN count(r) AS ratings;
MATCH (g:Genre) RETURN count(g) AS genres;
