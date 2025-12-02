SELECT
  ar.Name AS EloadoNev,
  al.Title AS AlbumCim,
  ROUND(SUM(t.Milliseconds) / 60000.0, 1) AS TeljesHosszPercben,
  COUNT(t.TrackId) AS ZeneszamokSzama
FROM
  Artist AS ar
  JOIN Album AS al ON ar.ArtistId = al.ArtistId
  JOIN Track AS t ON al.AlbumId = t.AlbumId
WHERE
  t.UnitPrice > 1.0
GROUP BY
  ar.ArtistId,
  al.AlbumId
HAVING
  COUNT(t.TrackId) >= 5
ORDER BY
  EloadoNev,
  AlbumCim;