SELECT 
    Artist.Name AS "Artist name",
    Album.Title AS "Album type",
    COALESCE(MIN(Genre.Name), 'ismeretlen') AS "Genre name",
    CASE 
        WHEN MIN(Track.Composer) = Artist.Name THEN '<same>'
        ELSE MIN(Track.Composer)
    END AS "Composer"
FROM Album
JOIN Artist ON Album.ArtistId = Artist.ArtistId
LEFT JOIN Track ON Album.AlbumId = Track.AlbumId
LEFT JOIN Genre ON Track.GenreId = Genre.GenreId
GROUP BY Album.AlbumId, Artist.Name, Album.Title
ORDER BY "Artist name", "Album type";
