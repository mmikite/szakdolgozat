SELECT 
    Artist.Name AS "Artist name",
    Album.Title AS "Album title",
    ROUND(SUM(Track.Milliseconds) / 60000.0, 1) AS "Total length (minutes)",
    COUNT(Track.TrackId) AS "Number of tracks"
FROM Album
INNER JOIN Artist ON Album.ArtistId = Artist.ArtistId
INNER JOIN Track ON Track.AlbumId = Album.AlbumId
WHERE Track.UnitPrice <= 1
GROUP BY Artist.Name, Album.Title
HAVING COUNT(Track.TrackId) >= 5
ORDER BY Artist.Name, Album.Title;
