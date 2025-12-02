SELECT 
    ar.Name AS ArtistName,
    al.Title AS AlbumTitle,
    ROUND(SUM(CAST(t.Milliseconds AS REAL)) / 60000, 1) AS TotalMinutes,
    COUNT(t.TrackId) AS TrackCount
FROM Album al
JOIN Artist ar ON al.ArtistId = ar.ArtistId
JOIN Track t ON al.AlbumId = t.AlbumId
WHERE t.UnitPrice <= 1
GROUP BY al.AlbumId, ar.Name, al.Title
HAVING COUNT(t.TrackId) >= 5;
