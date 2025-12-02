SELECT 
    InvoiceId,
    CustomerId,
    InvoiceDate,
    BillingCountry,
    Total,
    ROUND(Total * 337.95, 2) AS Total_HUF,
    CASE 
        WHEN BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') THEN 'non-EU'
        ELSE 'EU'
    END AS EU,
    DATE(InvoiceDate, '+8 day') AS "Due date"
FROM Invoice
WHERE InvoiceDate BETWEEN '2009-01-01' AND '2009-03-31'
   OR InvoiceDate BETWEEN '2010-01-01' AND '2010-03-31'
ORDER BY "Due date" DESC;
