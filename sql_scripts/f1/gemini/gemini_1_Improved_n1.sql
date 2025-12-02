SELECT
    *,
    Total * 337.95 AS Total_HUF,
    CASE
        WHEN BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') THEN 'non-EU'
        ELSE 'EU'
    END AS EU,
    DATE(InvoiceDate, '+8 days') AS "Due date"
FROM
    Invoice
WHERE
    -- Optimalizálás: STRFTIME függvényhívások helyett közvetlen
    -- dátumtartomány-összehasonlítás (SARGable),
    -- ami lehetővé teszi az indexek használatát.
    -- Ez a tartomány lefedi 2009.01.01-től 2010.03.31-ig (pontosabban 2010.04.01 éjfél előtti)
    -- időszakot, ami megfelel a (2009 VAGY 2010 Q1) feltételnek.
    InvoiceDate >= '2009-01-01' AND InvoiceDate < '2010-04-01'
ORDER BY
    -- Optimalizálás: Az "Due date" (ami egy számított alias) helyett
    -- az alap oszlop (InvoiceDate) szerinti rendezés általában gyorsabb,
    -- és mivel a Due date (InvoiceDate + 8 nap) egy monoton transzformáció,
    -- az InvoiceDate szerinti csökkenő sorrend ugyanazt az eredményt adja.
    InvoiceDate DESC;