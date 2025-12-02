SELECT DISTINCT
    ar.Name AS "Artist name",
    al.Title AS "Album type",
    COALESCE(MIN(g.Name), 'ismeretlen') AS "Genre name",
    CASE 
        WHEN MIN(t.Composer) = ar.Name THEN '<same>'
        ELSE MIN(t.Composer)
    END AS "Composer"
FROM Album al
JOIN Artist ar ON al.ArtistId = ar.ArtistId
LEFT JOIN Track t ON al.AlbumId = t.AlbumId
LEFT JOIN Genre g ON t.GenreId = g.GenreId
GROUP BY ar.Name, al.Title, ar.ArtistId, al.AlbumId
ORDER BY ar.Name, al.Title;