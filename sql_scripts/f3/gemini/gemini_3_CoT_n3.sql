SELECT
  t1.Name AS "Artist name",
  t2.Title AS "Album title",
  ROUND(SUM(t3.Milliseconds / 60000.0), 1) AS "Total length (minutes)",
  COUNT(t3.TrackId) AS "Number of tracks"
FROM Artist AS t1
INNER JOIN Album AS t2
  ON t1.ArtistId = t2.ArtistId
INNER JOIN Track AS t3
  ON t2.AlbumId = t3.AlbumId
WHERE
  t3.UnitPrice > 1
GROUP BY
  t1.ArtistId,
  t2.AlbumId
HAVING
  COUNT(t3.TrackId) < 5
ORDER BY
  "Artist name",
  "Album title";