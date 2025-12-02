SELECT 
    InvoiceId,
    InvoiceDate,
    BillingCountry,
    Total,
    ROUND(Total * 337.95, 2) AS Total_HUF,
    CASE 
        WHEN BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') THEN 'non-EU'
        ELSE 'EU'
    END AS EU,
    DATE(InvoiceDate, '+8 days') AS "Due date"
FROM Invoice
WHERE 
    (strftime('%Y', InvoiceDate) = '2009' 
     AND strftime('%m', InvoiceDate) IN ('01', '02', '03'))
    OR
    (strftime('%Y', InvoiceDate) = '2010' 
     AND strftime('%m', InvoiceDate) IN ('01', '02', '03'))
ORDER BY "Due date" DESC;
