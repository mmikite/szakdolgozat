SELECT 
    ar.Name AS ArtistName,
    al.Title AS AlbumTitle,
    ROUND(SUM(t.Milliseconds) / 60000.0, 1) AS TotalMinutes,
    COUNT(*) AS TrackCount
FROM Track t
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
WHERE t.UnitPrice <= 1.0
GROUP BY al.AlbumId
HAVING COUNT(*) >= 5;
