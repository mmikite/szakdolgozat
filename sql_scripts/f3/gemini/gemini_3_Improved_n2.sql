WITH TrackAggregates AS (
  -- Először aggregáljuk a zeneszámokat AlbumId szerint
  -- Ez hatékonyabb, mert a nagy 'Track' táblát szűrjük és csoportosítjuk
  -- mielőtt összekapcsolnánk a másik két táblával.
  SELECT
    AlbumId,
    ROUND(SUM(Milliseconds / 60000.0), 1) AS TeljesHosszPerc,
    COUNT(TrackId) AS ZeneszamokSzama
  FROM
    Track
  WHERE
    UnitPrice > 1.0 -- (c) Szűrés ár alapján (aggregálás előtt)
  GROUP BY
    AlbumId
  HAVING
    COUNT(TrackId) >= 5 -- (e) Szűrés darabszám alapján (aggregálás után)
)
-- Most csatlakozzunk a már aggregált és szűrt adatokhoz
SELECT
  T_Artist.Name AS EloadoNev, -- (a)
  T_Album.Title AS AlbumCim, -- (a)
  T_Agg.TeljesHosszPerc, -- (b)
  T_Agg.ZeneszamokSzama -- (d)
FROM
  Album AS T_Album
JOIN Artist AS T_Artist
  ON T_Album.ArtistId = T_Artist.ArtistId
JOIN TrackAggregates AS T_Agg
  ON T_Album.AlbumId = T_Agg.AlbumId;