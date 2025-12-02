SELECT
  ar.Name AS "Artist name",
  a.Title AS "Album type",
  COALESCE(MIN(g.Name), 'ismeretlen') AS "Genre name",
  CASE
    WHEN MIN(t.Composer) = ar.Name THEN '<same>'
    ELSE MIN(t.Composer)
  END AS "Composer"
FROM
  Album AS a
  JOIN Artist AS ar ON a.ArtistId = ar.ArtistId
  LEFT JOIN Track AS t ON a.AlbumId = t.AlbumId
  LEFT JOIN Genre AS g ON t.GenreId = g.GenreId
GROUP BY
  a.AlbumId,
  ar.Name,
  a.Title
ORDER BY
  "Artist name",
  "Album type";