SELECT DISTINCT
    ar.Name AS "Artist name",
    al.Title AS "Album type",
    COALESCE(g.Name, 'ismeretlen') AS "Genre name",
    CASE 
        WHEN t.Composer = ar.Name THEN '<same>'
        ELSE t.Composer
    END AS "Composer"
FROM Artist ar
INNER JOIN Album al ON ar.ArtistId = al.ArtistId
LEFT JOIN Track t ON al.AlbumId = t.AlbumId
LEFT JOIN Genre g ON t.GenreId = g.GenreId
ORDER BY ar.Name, al.Title;