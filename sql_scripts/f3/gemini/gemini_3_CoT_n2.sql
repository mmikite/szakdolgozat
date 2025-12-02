SELECT
  ar.Name AS "Artist name",
  al.Title AS "Album title",
  ROUND(SUM(t.Milliseconds) / 60000.0, 1) AS "Total length (minutes)",
  COUNT(t.TrackId) AS "Number of tracks"
FROM
  Artist ar
JOIN
  Album al ON ar.ArtistId = al.ArtistId
JOIN
  Track t ON al.AlbumId = t.AlbumId
WHERE
  t.UnitPrice > 1
GROUP BY
  ar.Name,
  al.Title
HAVING
  COUNT(t.TrackId) < 5
ORDER BY
  "Artist name",
  "Album title";