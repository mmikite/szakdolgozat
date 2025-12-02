SELECT DISTINCT
    ar.Name AS "Artist name",
    al.Title AS "Album type",
    COALESCE(g.Name, 'ismeretlen') AS "Genre name",
    CASE
        WHEN t.Composer = ar.Name THEN '<same>'
        ELSE t.Composer
    END AS Composer
FROM
    Artist AS ar
JOIN
    Album AS al ON ar.ArtistId = al.ArtistId
LEFT JOIN
    Track AS t ON al.AlbumId = t.AlbumId
LEFT JOIN
    Genre AS g ON t.GenreId = g.GenreId
ORDER BY
    "Artist name", "Album type";