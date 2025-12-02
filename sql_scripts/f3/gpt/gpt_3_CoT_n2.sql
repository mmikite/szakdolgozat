SELECT 
    Artist.Name AS "Artist name",
    Album.Title AS "Album title",
    ROUND(SUM(Track.Milliseconds) / 60000.0, 1) AS "Total length (minutes)",
    COUNT(Track.TrackId) AS "Number of tracks"
FROM Artist
INNER JOIN Album ON Artist.ArtistId = Album.ArtistId
INNER JOIN Track ON Album.AlbumId = Track.AlbumId
WHERE Track.UnitPrice <= 1
GROUP BY Artist.Name, Album.Title
HAVING COUNT(Track.TrackId) >= 5
ORDER BY Artist.Name, Album.Title;
