SELECT
  T2.Name AS "Artist name",
  T1.Title AS "Album type",
  COALESCE(MIN(T4.Name), 'ismeretlen') AS "Genre name",
  MIN(
    CASE
      WHEN T3.Composer = T2.Name THEN '<same>'
      ELSE T3.Composer
    END
  ) AS "Composer"
FROM
  Album AS T1
  INNER JOIN Artist AS T2 ON T1.ArtistId = T2.ArtistId
  LEFT JOIN Track AS T3 ON T1.AlbumId = T3.AlbumId
  LEFT JOIN Genre AS T4 ON T3.GenreId = T4.GenreId
GROUP BY
  T1.AlbumId,
  T2.Name,
  T1.Title
ORDER BY
  "Artist name" ASC,
  "Album type" ASC;