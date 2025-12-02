SELECT
  T1.Name AS ArtistName,
  T2.Title AS AlbumTitle,
  ROUND(SUM(T3.Milliseconds) / 60000.0, 1) AS TotalDurationMinutes,
  COUNT(T3.TrackId) AS TrackCount
FROM Artist AS T1
JOIN Album AS T2
  ON T1.ArtistId = T2.ArtistId
JOIN Track AS T3
  ON T2.AlbumId = T3.AlbumId
WHERE
  T3.UnitPrice > 1.0
GROUP BY
  T1.ArtistId,
  T1.Name,
  T2.AlbumId,
  T2.Title
HAVING
  COUNT(T3.TrackId) >= 5;