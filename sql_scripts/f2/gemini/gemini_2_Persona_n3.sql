SELECT DISTINCT
    ar.Name AS "Artist name",
    al.Title AS "Album type",
    COALESCE(ge.Name, 'ismeretlen') AS "Genre name",
    CASE 
        WHEN tr.Composer = ar.Name THEN '<same>'
        ELSE tr.Composer 
    END AS Composer
FROM 
    Artist AS ar
JOIN 
    Album AS al ON ar.ArtistId = al.ArtistId
LEFT JOIN 
    Track AS tr ON al.AlbumId = tr.AlbumId
LEFT JOIN 
    Genre AS ge ON tr.GenreId = ge.GenreId
ORDER BY 
    "Artist name", 
    "Album type";