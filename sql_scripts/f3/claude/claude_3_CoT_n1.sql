SELECT DISTINCT
    Artist.Name AS "Artist name",
    Album.Title AS "Album type",
    COALESCE(Genre.Name, 'ismeretlen') AS "Genre name",
    CASE 
        WHEN Track.Composer = Artist.Name THEN '<same>'
        ELSE Track.Composer
    END AS "Composer"
FROM Album
INNER JOIN Artist ON Album.ArtistId = Artist.ArtistId
LEFT JOIN Track ON Album.AlbumId = Track.AlbumId
LEFT JOIN Genre ON Track.GenreId = Genre.GenreId
ORDER BY Artist.Name, Album.Title;