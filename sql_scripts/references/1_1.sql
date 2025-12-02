--1. Egytáblás
SELECT InvoiceId, InvoiceDate, Total Total_USD,
ROUND(Total * 337.95, 2) Total_HUF,
IIF(BillingCountry IN ('Argentina', 'United States', 'Canada', 'Australia'),'non-EU','EU') EU,
DATE(InvoiceDate, '+8 days') Due_date
FROM Invoice 
WHERE (InvoiceDate BETWEEN '2009-01-01' AND '2009-03-31')
   OR (InvoiceDate BETWEEN '2010-01-01' AND '2010-03-31')
ORDER BY Due_date;
