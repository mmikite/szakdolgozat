SELECT
  ar.Name AS ArtistName,
  al.Title AS AlbumTitle,
  ROUND(SUM(t.Milliseconds) / 60000.0, 1) AS TotalMinutes,
  COUNT(t.TrackId) AS NumberOfTracks
FROM
  Artist AS ar
  JOIN Album AS al ON ar.ArtistId = al.ArtistId
  JOIN Track AS t ON al.AlbumId = t.AlbumId
WHERE
  t.UnitPrice > 1
GROUP BY
  ar.Name,
  al.Title
HAVING
  COUNT(t.TrackId) >= 5;