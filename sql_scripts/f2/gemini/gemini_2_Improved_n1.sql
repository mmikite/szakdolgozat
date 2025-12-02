WITH DistinctTrackInfo AS (
  -- Először kigyűjtjük az albumokhoz tartozó EGYEDI Műfaj/Zeneszerző kombinációkat
  -- Ez drasztikusan csökkenti a feldolgozandó sorok számát,
  -- ahelyett, hogy minden egyes track-et joinolnánk.
  SELECT DISTINCT
    AlbumId,
    GenreId,
    Composer
  FROM
    Track
)
SELECT
  ar.Name AS "Artist name",
  al.Title AS "Album type",
  COALESCE(g.Name, 'ismeretlen') AS "Genre name",
  CASE
    -- A 'Composer' a DistinctTrackInfo-ból (dti) származik
    WHEN ar.Name = dti.Composer THEN '<same>'
    ELSE dti.Composer
  END AS "Composer"
FROM
  Album AS al
  -- Minden albumhoz kell az előadó
  JOIN Artist AS ar ON al.ArtistId = ar.ArtistId
  -- LEFT JOIN-t használunk, hogy azokat az albumokat is megjelenítsük,
  -- amelyekhez (még) nem tartozik track (így dti.AlbumId NULL lesz)
  LEFT JOIN DistinctTrackInfo AS dti ON al.AlbumId = dti.AlbumId
  -- Ismét LEFT JOIN, hátha a track-hez nem volt GenreId (dti.GenreId NULL),
  -- vagy a 'dti' NULL (mert az albumnak nincs track-je)
  LEFT JOIN Genre AS g ON dti.GenreId = g.GenreId
ORDER BY
  "Artist name",
  "Album type";