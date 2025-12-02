SELECT 
    Invoice.InvoiceId,
    Invoice.CustomerId,
    Invoice.InvoiceDate,
    Invoice.BillingCountry,
    Invoice.Total,
    ROUND(Invoice.Total * 337.95, 2) AS Total_HUF,
    CASE 
        WHEN BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') THEN 'non-EU'
        ELSE 'EU'
    END AS EU,
    DATE(Invoice.InvoiceDate, '+8 day') AS "Due date"
FROM Invoice
WHERE 
    (strftime('%Y', Invoice.InvoiceDate) = '2009' AND strftime('%m', Invoice.InvoiceDate) IN ('01','02','03'))
    OR (strftime('%Y', Invoice.InvoiceDate) = '2010' AND strftime('%m', Invoice.InvoiceDate) IN ('01','02','03'))
ORDER BY "Due date" DESC;
