SELECT 
    ar.Name AS "Artist name",
    al.Title AS "Album type",
    COALESCE(g.Name, 'ismeretlen') AS "Genre name",
    CASE 
        WHEN t.Composer IS NULL OR t.Composer = ar.Name THEN '<same>'
        ELSE t.Composer
    END AS "Composer"
FROM Album al
JOIN Artist ar ON al.ArtistId = ar.ArtistId
LEFT JOIN Track t ON t.AlbumId = al.AlbumId
LEFT JOIN Genre g ON t.GenreId = g.GenreId
GROUP BY ar.Name, al.Title, g.Name, 
         CASE 
            WHEN t.Composer IS NULL OR t.Composer = ar.Name THEN '<same>'
            ELSE t.Composer
         END
ORDER BY ar.Name, al.Title;
