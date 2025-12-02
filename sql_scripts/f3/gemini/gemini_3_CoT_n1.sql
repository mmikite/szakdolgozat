SELECT
  AR.Name AS "Artist name",
  AL.Title AS "Album title",
  ROUND(SUM(T.Milliseconds) / 60000.0, 1) AS "Total length (minutes)",
  COUNT(T.TrackId) AS "Number of tracks"
FROM
  Artist AS AR
  JOIN Album AS AL
    ON AR.ArtistId = AL.ArtistId
  JOIN Track AS T
    ON AL.AlbumId = T.AlbumId
WHERE
  T.UnitPrice > 1
GROUP BY
  AR.Name,
  AL.Title
HAVING
  COUNT(T.TrackId) >= 5
ORDER BY
  "Artist name",
  "Album title";