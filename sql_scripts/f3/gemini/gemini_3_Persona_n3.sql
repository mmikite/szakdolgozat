SELECT
  ar.Name AS EloadoNev,
  al.Title AS AlbumCim,
  COUNT(t.TrackId) AS ZeneszamokSzama,
  ROUND(SUM(t.Milliseconds) / 60000.0, 1) AS TeljesHosszPercben
FROM
  Track AS t
  JOIN Album AS al ON t.AlbumId = al.AlbumId
  JOIN Artist AS ar ON al.ArtistId = ar.ArtistId
WHERE
  t.UnitPrice > 1.00
GROUP BY
  al.AlbumId,
  ar.Name,
  al.Title
HAVING
  COUNT(t.TrackId) >= 5
ORDER BY
  EloadoNev,
  AlbumCim;