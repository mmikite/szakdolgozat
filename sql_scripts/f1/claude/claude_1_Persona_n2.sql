SELECT 
    InvoiceId,
    CustomerId,
    InvoiceDate,
    BillingAddress,
    BillingCity,
    BillingState,
    BillingCountry,
    BillingPostalCode,
    Total,
    Total * 337.95 AS Total_HUF,
    CASE 
        WHEN BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') THEN 'non-EU'
        ELSE 'EU'
    END AS EU,
    DATE(InvoiceDate, '+8 days') AS 'Due date'
FROM Invoice
WHERE (CAST(STRFTIME('%Y', InvoiceDate) AS INTEGER) = 2009 
       OR CAST(STRFTIME('%Y', InvoiceDate) AS INTEGER) = 2010)
  AND CAST(STRFTIME('%m', InvoiceDate) AS INTEGER) BETWEEN 1 AND 3
ORDER BY DATE(InvoiceDate, '+8 days') DESC;