SELECT 
    InvoiceId,
    InvoiceDate,
    Total,
    Total * 337.95 AS Total_HUF,
    CASE 
        WHEN BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') THEN 'non-EU'
        ELSE 'EU'
    END AS EU,
    DATE(InvoiceDate, '+8 day') AS "Due date"
FROM Invoice
WHERE (InvoiceDate >= '2009-01-01' AND InvoiceDate <= '2009-03-31')
   OR (InvoiceDate >= '2010-01-01' AND InvoiceDate <= '2010-03-31')
ORDER BY "Due date" DESC;