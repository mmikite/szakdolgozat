SELECT DISTINCT
  AR.Name AS "Artist name",
  AL.Title AS "Album type",
  COALESCE(G.Name, 'ismeretlen') AS "Genre name",
  CASE
    WHEN T.Composer = AR.Name THEN '<same>'
    ELSE T.Composer
  END AS Composer
FROM
  Artist AS AR
  JOIN Album AS AL ON AR.ArtistId = AL.ArtistId
  LEFT JOIN Track AS T ON AL.AlbumId = T.AlbumId
  LEFT JOIN Genre AS G ON T.GenreId = G.GenreId
ORDER BY
  "Artist name",
  "Album type";