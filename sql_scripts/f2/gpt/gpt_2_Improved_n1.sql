SELECT 
    ar.Name AS "Artist name",
    al.Title AS "Album title",
    COALESCE(g.Name, 'ismeretlen') AS "Genre name",
    CASE 
        WHEN t.Composer = ar.Name OR t.Composer IS NULL THEN '<same>'
        ELSE t.Composer
    END AS Composer
FROM Album al
JOIN Artist ar ON al.ArtistId = ar.ArtistId
LEFT JOIN Track t ON t.AlbumId = al.AlbumId
LEFT JOIN Genre g ON t.GenreId = g.GenreId
GROUP BY ar.Name, al.Title, COALESCE(g.Name, 'ismeretlen'), Composer
ORDER BY ar.Name, al.Title;
