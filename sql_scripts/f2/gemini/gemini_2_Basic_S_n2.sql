SELECT DISTINCT
    A.Name AS "Artist name",
    Al.Title AS "Album type",
    COALESCE(G.Name, 'ismeretlen') AS "Genre name",
    CASE
        WHEN T.Composer = A.Name THEN '<same>'
        ELSE T.Composer
    END AS Composer
FROM
    Artist AS A
JOIN
    Album AS Al ON A.ArtistId = Al.ArtistId
LEFT JOIN
    Track AS T ON Al.AlbumId = T.AlbumId
LEFT JOIN
    Genre AS G ON T.GenreId = G.GenreId
ORDER BY
    "Artist name", "Album type";