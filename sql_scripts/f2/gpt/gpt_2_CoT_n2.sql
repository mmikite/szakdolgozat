SELECT
    Artist.Name AS "Artist name",
    Album.Title AS "Album type",
    COALESCE(MAX(Genre.Name), 'ismeretlen') AS "Genre name",
    COALESCE(
        MAX(CASE WHEN Track.Composer = Artist.Name THEN '<same>' ELSE Track.Composer END),
        'ismeretlen'
    ) AS "Composer"
FROM Album
JOIN Artist ON Album.ArtistId = Artist.ArtistId
LEFT JOIN Track ON Album.AlbumId = Track.AlbumId
LEFT JOIN Genre ON Track.GenreId = Genre.GenreId
GROUP BY Album.AlbumId
ORDER BY Artist.Name, Album.Title;
