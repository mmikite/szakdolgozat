SELECT
  T1.Name AS EloadoNeve,
  T2.Title AS AlbumCime,
  ROUND(SUM(T3.Milliseconds) / 1000.0 / 60.0, 1) AS TeljesHosszPercben,
  COUNT(T3.TrackId) AS ZeneszamokSzama
FROM
  Artist AS T1
  JOIN Album AS T2 ON T1.ArtistId = T2.ArtistId
  JOIN Track AS T3 ON T2.AlbumId = T3.AlbumId
WHERE
  T3.UnitPrice > 1.00
GROUP BY
  T1.Name,
  T2.Title
HAVING
  COUNT(T3.TrackId) >= 5
ORDER BY
  EloadoNeve,
  AlbumCime;