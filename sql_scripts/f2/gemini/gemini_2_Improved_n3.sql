SELECT
  A.Name AS "Artist name",
  B.Title AS "Album type",
  COALESCE(G.Name, 'ismeretlen') AS "Genre name",
  CASE
    WHEN T_Distinct.Composer = A.Name THEN '<same>'
    ELSE T_Distinct.Composer
  END AS "Composer"
FROM Artist AS A
JOIN Album AS B
  ON A.ArtistId = B.ArtistId
LEFT JOIN (
  -- Előbb futtatjuk a DISTINCT-et a Track táblán,
  -- hogy csökkentsük a sorok számát a fő join előtt.
  SELECT DISTINCT
    AlbumId,
    GenreId,
    Composer
  FROM Track
) AS T_Distinct
  ON B.AlbumId = T_Distinct.AlbumId
LEFT JOIN Genre AS G
  ON T_Distinct.GenreId = G.GenreId
ORDER BY
  "Artist name",
  "Album type";