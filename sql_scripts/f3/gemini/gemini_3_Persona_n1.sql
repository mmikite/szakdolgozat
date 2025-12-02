SELECT
  T1.Name AS ArtistName,
  T2.Title AS AlbumTitle,
  COUNT(T3.TrackId) AS TrackCount,
  ROUND(SUM(T3.Milliseconds) / 60000.0, 1) AS TotalMinutes
FROM Artist AS T1
INNER JOIN Album AS T2
  ON T1.ArtistId = T2.ArtistId
INNER JOIN Track AS T3
  ON T2.AlbumId = T3.AlbumId
WHERE
  T3.UnitPrice > 1.0
GROUP BY
  T2.AlbumId -- Elsődleges kulcs alapján csoportosítunk (hatékonyabb)
HAVING
  TrackCount >= 5
ORDER BY
  ArtistName,
  AlbumTitle;