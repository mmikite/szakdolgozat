--1. Aggregált
SELECT 
    ar.Name AS "Artist name",
    al.Title AS "Album title",
    ROUND(SUM(t.Milliseconds) / 60000.0, 1) AS "Length in minutes",
    COUNT(t.TrackID) AS "No. of Tracks"
    FROM album al
JOIN artist ar ON al.ArtistId = ar.ArtistId
JOIN track t ON AL.AlbumId = t.AlbumId
WHERE t.UnitPrice <= 1
GROUP BY ar.Name, al.Title
HAVING COUNT(t.TrackId) >= 5
ORDER BY ar.Name, al.Title;
