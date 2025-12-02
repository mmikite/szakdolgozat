WITH DistinctTrackInfo AS (
    -- Először összegyűjtjük az egyedi AlbumId, GenreId és Composer kombinációkat a Track táblából.
    -- Ez a lépés helyettesíti a külső DISTINCT-et, és hatékonyabb,
    -- mert a nagy Track táblát csökkenti le a csatlakozás előtt.
    SELECT
        AlbumId,
        GenreId,
        Composer
    FROM
        Track
    GROUP BY
        AlbumId,
        GenreId,
        Composer
)
SELECT
    A.Name AS "Artist name",
    Al.Title AS "Album type",
    COALESCE(G.Name, 'ismeretlen') AS "Genre name",
    CASE
        -- A CASE-t az Artist névre (A.Name) és a Track zeneszerzőjére (T.Composer) kell alkalmazni.
        WHEN T.Composer = A.Name THEN '<same>'
        ELSE T.Composer
    END AS Composer
FROM
    Artist AS A
JOIN
    Album AS Al ON A.ArtistId = Al.ArtistId
LEFT JOIN
    -- A csökkentett, egyedi adatokat tartalmazó CTE-hez csatlakozunk.
    DistinctTrackInfo AS T ON Al.AlbumId = T.AlbumId
LEFT JOIN
    -- A műfajhoz (Genre) továbbra is LEFT JOIN szükséges.
    Genre AS G ON T.GenreId = G.GenreId
ORDER BY
    "Artist name", "Album type";