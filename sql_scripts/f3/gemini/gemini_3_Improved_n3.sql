WITH AlbumStats AS (
  -- Először összesítjük a Track táblát albumonként,
  -- de csak az 1.0-nál drágább zeneszámokat figyelembe véve.
  SELECT
    AlbumId,
    COUNT(TrackId) AS TrackCount,
    SUM(Milliseconds) AS TotalMilliseconds
  FROM Track
  WHERE
    UnitPrice > 1.0
  GROUP BY
    AlbumId
  -- Azonnal kiszűrjük azokat az albumokat,
  -- amelyeknek 5-nél kevesebb drága zeneszáma van.
  HAVING
    COUNT(TrackId) >= 5
)
-- Ezután a már megszűrt és összesített, kis méretű eredményhalmazt
-- (AlbumStats) kötjük össze a metaadat táblákkal (Album, Artist).
-- Ez hatékonyabb, mintha előbb az összes táblát összekötnénk és utána csoportosítanánk.
SELECT
  T_Artist.Name AS ArtistName,
  T_Album.Title AS AlbumTitle,
  ROUND(T_Stats.TotalMilliseconds / 60000.0, 1) AS TotalDurationMinutes,
  T_Stats.TrackCount
FROM AlbumStats AS T_Stats
JOIN Album AS T_Album
  ON T_Stats.AlbumId = T_Album.AlbumId
JOIN Artist AS T_Artist
  ON T_Album.ArtistId = T_Artist.ArtistId;