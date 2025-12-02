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
        WHEN BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia') 
        THEN 'non-EU' 
        ELSE 'EU' 
    END AS "EU",
    DATE(InvoiceDate, '+8 day') AS "Due date"
FROM Invoice
WHERE (strftime('%Y', InvoiceDate) = '2009' OR strftime('%Y', InvoiceDate) = '2010')
  AND (strftime('%m', InvoiceDate) BETWEEN '01' AND '03')
ORDER BY "Due date" DESC;
