SELECT
  T1.Name AS ArtistName,
  T2.Title AS AlbumTitle,
  ROUND(CAST(SUM(T3.Milliseconds) AS REAL) / 60000, 1) AS TotalMinutes,
  COUNT(T3.TrackId) AS NumberOfTracks
FROM
  Artist AS T1
  JOIN Album AS T2 ON T1.ArtistId = T2.ArtistId
  JOIN Track AS T3 ON T2.AlbumId = T3.AlbumId
WHERE
  T3.UnitPrice > 1
GROUP BY
  T1.Name,
  T2.Title
HAVING
  COUNT(T3.TrackId) >= 5;