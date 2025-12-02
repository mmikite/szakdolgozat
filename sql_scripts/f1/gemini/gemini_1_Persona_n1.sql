SELECT
  InvoiceId,
  InvoiceDate,
  BillingCountry,
  Total,
  Total * 337.95 AS Total_HUF,
  CASE
    WHEN BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') THEN 'non-EU'
    ELSE 'EU'
  END AS EU,
  DATE(InvoiceDate, '+8 days') AS "Due date"
FROM
  Invoice
WHERE
  -- (a) Szűrés 2009-re VAGY 2010 Q1-re (jan 1. - márc 31.)
  -- Ez az indexbarát (SARGable) tartomány-összehasonlítás gyorsabb,
  -- mint a STRFTIME() függvény használata a WHERE ágban.
  (InvoiceDate >= '2009-01-01' AND InvoiceDate < '2010-04-01')
ORDER BY
  "Due date" DESC;