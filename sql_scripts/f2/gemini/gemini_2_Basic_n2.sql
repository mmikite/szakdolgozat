SELECT DISTINCT
  t1.Name AS "Artist name",
  t2.Title AS "Album type",
  COALESCE(t4.Name, 'ismeretlen') AS "Genre name",
  CASE
    WHEN t3.Composer = t1.Name THEN '<same>'
    ELSE t3.Composer
  END AS "Composer"
FROM Artist AS t1
JOIN Album AS t2
  ON t1.ArtistId = t2.ArtistId
LEFT JOIN Track AS t3
  ON t2.AlbumId = t3.AlbumId
LEFT JOIN Genre AS t4
  ON t3.GenreId = t4.GenreId
ORDER BY
  "Artist name",
  "Album type";