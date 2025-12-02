--1. Többtáblás
SELECT 
    ar.Name AS "Artist name",
    al.Title AS "Album type",
    IIF(g.Name IS NULL, 'ismeretlen', g.Name) "Genre name",
    IIF(t.Composer = ar.Name, "<same>", t.Composer) "Composer"
FROM album al
JOIN artist ar ON al.ArtistId = ar.ArtistId
LEFT JOIN track t ON al.AlbumId = t.AlbumId
LEFT JOIN genre g ON t.GenreId = g.GenreId
GROUP BY ar.Name, al.Title
ORDER BY ar.Name, al.Title