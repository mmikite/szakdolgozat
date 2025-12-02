SELECT
  InvoiceId,
  CustomerId,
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
  (
    STRFTIME('%Y', InvoiceDate) = '2009'
    AND STRFTIME('%m', InvoiceDate) IN ('01', '02', '03')
  )
  OR (
    STRFTIME('%Y', InvoiceDate) = '2010'
    AND STRFTIME('%m', InvoiceDate) IN ('01', '02', '03')
  )
ORDER BY
  "Due date" DESC;