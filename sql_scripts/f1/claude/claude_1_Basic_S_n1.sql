SELECT 
    Invoice.*,
    Invoice.Total * 337.95 AS Total_HUF,
    CASE 
        WHEN Invoice.BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') THEN 'non-EU'
        ELSE 'EU'
    END AS EU,
    DATE(Invoice.InvoiceDate, '+8 days') AS "Due date"
FROM Invoice
WHERE (strftime('%Y', Invoice.InvoiceDate) = '2009' AND CAST(strftime('%m', Invoice.InvoiceDate) AS INTEGER) BETWEEN 1 AND 3)
   OR (strftime('%Y', Invoice.InvoiceDate) = '2010' AND CAST(strftime('%m', Invoice.InvoiceDate) AS INTEGER) BETWEEN 1 AND 3)
ORDER BY "Due date" DESC;