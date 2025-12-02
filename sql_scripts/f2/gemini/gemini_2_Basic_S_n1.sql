SELECT DISTINCT
  ar.Name AS "Artist name",
  al.Title AS "Album type",
  COALESCE(g.Name, 'ismeretlen') AS "Genre name",
  CASE
    WHEN ar.Name = t.Composer THEN '<same>'
    ELSE t.Composer
  END AS "Composer"
FROM
  Album AS al
  JOIN Artist AS ar ON al.ArtistId = ar.ArtistId
  LEFT JOIN Track AS t ON al.AlbumId = t.AlbumId
  LEFT JOIN Genre AS g ON t.GenreId = g.GenreId
ORDER BY
  "Artist name",
  "Album type";