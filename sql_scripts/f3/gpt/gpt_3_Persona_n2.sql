SELECT
    ar.Name AS ArtistName,
    al.Title AS AlbumTitle,
    ROUND(SUM(t.Milliseconds) / 60000.0, 1) AS TotalMinutes,
    COUNT(t.TrackId) AS TrackCount
FROM Album al
JOIN Artist ar ON al.ArtistId = ar.ArtistId
JOIN Track t ON al.AlbumId = t.AlbumId
WHERE t.UnitPrice <= 1.0
GROUP BY al.AlbumId, ar.Name, al.Title
HAVING COUNT(t.TrackId) >= 5
ORDER BY ar.Name, al.Title;
