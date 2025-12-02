SELECT DISTINCT
  T1.Name AS "Artist name",
  T2.Title AS "Album type",
  COALESCE(T4.Name, 'ismeretlen') AS "Genre name",
  CASE
    WHEN T3.Composer = T1.Name THEN '<same>'
    ELSE T3.Composer
  END AS "Composer"
FROM
  Artist AS T1
  INNER JOIN Album AS T2 ON T1.ArtistId = T2.ArtistId
  LEFT JOIN Track AS T3 ON T2.AlbumId = T3.AlbumId
  LEFT JOIN Genre AS T4 ON T3.GenreId = T4.GenreId
ORDER BY
  "Artist name",
  "Album type";