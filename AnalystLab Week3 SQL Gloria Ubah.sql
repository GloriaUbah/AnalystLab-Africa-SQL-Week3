/* ============================================================
   ANALYSTLAB AFRICA — WEEK 3: SQL & DATA QUERYING
   Intern: Gloria Ubah | Batch B (June - August 2026)
   Datasets: Chinook Database (Music Store) | Sales Data Sample
   ============================================================ */


/* ============================================================
   PART 1: CHINOOK DATABASE (MUSIC STORE)
   ============================================================ */

/* ------------------------------------------------------------
   1. DATABASE SETUP — Understanding Schema Relationships
   ------------------------------------------------------------
   Key Tables:
   - Customer (CustomerId PK)
   - Invoice (InvoiceId PK, CustomerId FK)
   - InvoiceLine (InvoiceLineId PK, InvoiceId FK, TrackId FK)
   - Track (TrackId PK, AlbumId FK, GenreId FK)
   - Album (AlbumId PK, ArtistId FK)
   - Artist (ArtistId PK)
   - Genre (GenreId PK)
   - Employee (EmployeeId PK, ReportsTo FK to itself)

   Relationships:
   Customer 1---* Invoice 1---* InvoiceLine *---1 Track
   Track *---1 Album *---1 Artist
   Track *---1 Genre
   ------------------------------------------------------------ */

-- Preview each core table
SELECT * FROM Customer LIMIT 5;
SELECT * FROM Invoice LIMIT 5;
SELECT * FROM InvoiceLine LIMIT 5;
SELECT * FROM Track LIMIT 5;


/* ------------------------------------------------------------
   2. CORE SQL QUERIES
   ------------------------------------------------------------ */

-- 2.1 SELECT, WHERE, ORDER BY
-- All customers from Brazil, ordered by last name
SELECT CustomerId, FirstName, LastName, City, Country
FROM Customer
WHERE Country = 'Brazil'
ORDER BY LastName ASC;

-- Invoices over $10, most expensive first
SELECT InvoiceId, CustomerId, InvoiceDate, Total
FROM Invoice
WHERE Total > 10
ORDER BY Total DESC;

-- 2.2 GROUP BY, HAVING
-- Total revenue per country
SELECT BillingCountry, SUM(Total) AS total_revenue
FROM Invoice
GROUP BY BillingCountry
ORDER BY total_revenue DESC;

-- Countries with more than 10 invoices (HAVING filters aggregated results)
SELECT BillingCountry, COUNT(InvoiceId) AS invoice_count
FROM Invoice
GROUP BY BillingCountry
HAVING COUNT(InvoiceId) > 10
ORDER BY invoice_count DESC;

-- 2.3 Aggregate Functions: SUM, AVG, COUNT
SELECT
    COUNT(InvoiceId)        AS total_invoices,
    SUM(Total)               AS total_revenue,
    AVG(Total)                AS average_invoice_value,
    MIN(Total)                AS smallest_invoice,
    MAX(Total)                AS largest_invoice
FROM Invoice;


/* ------------------------------------------------------------
   3. ADVANCED SQL CONCEPTS
   ------------------------------------------------------------ */

-- 3.1 INNER JOIN — Invoice with Customer details
SELECT
    i.InvoiceId,
    c.FirstName,
    c.LastName,
    i.InvoiceDate,
    i.Total
FROM Invoice i
INNER JOIN Customer c ON i.CustomerId = c.CustomerId
ORDER BY i.InvoiceDate DESC
LIMIT 20;

-- 3.2 LEFT JOIN — All customers, including those who never purchased
SELECT
    c.CustomerId,
    c.FirstName,
    c.LastName,
    COUNT(i.InvoiceId) AS number_of_invoices
FROM Customer c
LEFT JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId, c.FirstName, c.LastName
ORDER BY number_of_invoices ASC;

-- 3.3 Multi-table JOIN — Track details with Album, Artist, and Genre
SELECT
    t.Name          AS track_name,
    al.Title        AS album_title,
    ar.Name         AS artist_name,
    g.Name          AS genre_name,
    t.UnitPrice
FROM Track t
INNER JOIN Album al ON t.AlbumId = al.AlbumId
INNER JOIN Artist ar ON al.ArtistId = ar.ArtistId
INNER JOIN Genre g ON t.GenreId = g.GenreId
LIMIT 20;

-- 3.4 RIGHT JOIN equivalent (SQLite has no RIGHT JOIN — simulate with LEFT JOIN reversed)
-- All tracks, including ones never purchased (LEFT JOIN from Track to InvoiceLine)
SELECT
    t.TrackId,
    t.Name,
    COUNT(il.InvoiceLineId) AS times_purchased
FROM Track t
LEFT JOIN InvoiceLine il ON t.TrackId = il.TrackId
GROUP BY t.TrackId, t.Name
ORDER BY times_purchased ASC
LIMIT 20;

-- 3.5 Subquery — Customers who spent more than the average invoice total
SELECT FirstName, LastName, CustomerId
FROM Customer
WHERE CustomerId IN (
    SELECT CustomerId
    FROM Invoice
    GROUP BY CustomerId
    HAVING SUM(Total) > (SELECT AVG(Total) FROM Invoice)
);

-- 3.6 Subquery in SELECT — Each track's price vs the average track price
SELECT
    Name,
    UnitPrice,
    (SELECT AVG(UnitPrice) FROM Track) AS avg_track_price,
    UnitPrice - (SELECT AVG(UnitPrice) FROM Track) AS price_difference
FROM Track
LIMIT 20;

-- 3.7 Window Functions — ROW_NUMBER, RANK, PARTITION BY
-- Rank customers by total spend
SELECT
    c.FirstName,
    c.LastName,
    SUM(i.Total) AS total_spent,
    RANK() OVER (ORDER BY SUM(i.Total) DESC) AS spend_rank
FROM Customer c
INNER JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId, c.FirstName, c.LastName
ORDER BY spend_rank;

-- ROW_NUMBER — Number each invoice per customer chronologically
SELECT
    CustomerId,
    InvoiceId,
    InvoiceDate,
    Total,
    ROW_NUMBER() OVER (PARTITION BY CustomerId ORDER BY InvoiceDate) AS invoice_sequence
FROM Invoice
ORDER BY CustomerId, invoice_sequence;

-- PARTITION BY — Rank tracks by price within each genre
SELECT
    g.Name AS genre,
    t.Name AS track,
    t.UnitPrice,
    RANK() OVER (PARTITION BY g.Name ORDER BY t.UnitPrice DESC) AS price_rank_in_genre
FROM Track t
INNER JOIN Genre g ON t.GenreId = g.GenreId
ORDER BY genre, price_rank_in_genre;


/* ------------------------------------------------------------
   4. BUSINESS PROBLEM SOLVING
   ------------------------------------------------------------ */

-- 4.1 Top-Performing Customers by Revenue
SELECT
    c.FirstName,
    c.LastName,
    c.Country,
    SUM(i.Total) AS total_spent
FROM Customer c
INNER JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId, c.FirstName, c.LastName, c.Country
ORDER BY total_spent DESC
LIMIT 10;

-- 4.2 Top-Selling Tracks by Quantity
SELECT
    t.Name AS track_name,
    ar.Name AS artist_name,
    SUM(il.Quantity) AS total_quantity_sold
FROM InvoiceLine il
INNER JOIN Track t ON il.TrackId = t.TrackId
INNER JOIN Album al ON t.AlbumId = al.AlbumId
INNER JOIN Artist ar ON al.ArtistId = ar.ArtistId
GROUP BY t.TrackId, t.Name, ar.Name
ORDER BY total_quantity_sold DESC
LIMIT 10;

-- 4.3 Revenue Trends Over Time (Yearly)
SELECT
    strftime('%Y', InvoiceDate) AS year,
    SUM(Total) AS yearly_revenue
FROM Invoice
GROUP BY year
ORDER BY year;

-- 4.4 Revenue Trends Over Time (Monthly)
SELECT
    strftime('%Y-%m', InvoiceDate) AS year_month,
    SUM(Total) AS monthly_revenue
FROM Invoice
GROUP BY year_month
ORDER BY year_month;

-- 4.5 Customer Purchasing Behavior — Average Order Value by Country
SELECT
    BillingCountry,
    COUNT(InvoiceId) AS number_of_orders,
    SUM(Total) AS total_revenue,
    ROUND(AVG(Total), 2) AS average_order_value
FROM Invoice
GROUP BY BillingCountry
ORDER BY total_revenue DESC;

-- 4.6 Most Popular Genres by Revenue
SELECT
    g.Name AS genre,
    SUM(il.UnitPrice * il.Quantity) AS genre_revenue
FROM InvoiceLine il
INNER JOIN Track t ON il.TrackId = t.TrackId
INNER JOIN Genre g ON t.GenreId = g.GenreId
GROUP BY g.Name
ORDER BY genre_revenue DESC;


/* ------------------------------------------------------------
   5. QUERY OPTIMIZATION
   ------------------------------------------------------------ */

-- 5.1 Indexing concepts — creating indexes on frequently filtered/joined columns
CREATE INDEX IF NOT EXISTS idx_invoice_customerid ON Invoice(CustomerId);
CREATE INDEX IF NOT EXISTS idx_invoiceline_invoiceid ON InvoiceLine(InvoiceId);
CREATE INDEX IF NOT EXISTS idx_invoiceline_trackid ON InvoiceLine(TrackId);
CREATE INDEX IF NOT EXISTS idx_track_albumid ON Track(AlbumId);
CREATE INDEX IF NOT EXISTS idx_track_genreid ON Track(GenreId);

-- 5.2 Clean, readable query example (well-aliased, formatted, commented)
-- Goal: Find top 5 countries by revenue with number of unique customers
SELECT
    i.BillingCountry                       AS country,
    COUNT(DISTINCT i.CustomerId)            AS unique_customers,
    SUM(i.Total)                            AS total_revenue,
    ROUND(SUM(i.Total) / COUNT(DISTINCT i.CustomerId), 2) AS revenue_per_customer
FROM Invoice i
GROUP BY i.BillingCountry
ORDER BY total_revenue DESC
LIMIT 5;


/* ============================================================
   PART 2: SALES DATASET (Sample Sales Data)
   ============================================================ */

/* ------------------------------------------------------------
   1. DATABASE SETUP
   ------------------------------------------------------------
   Single flat table: sales
   Key columns: ordernumber, customername, orderdate, sales,
   quantityordered, priceeach, productline, country, dealsize
   ------------------------------------------------------------ */

SELECT * FROM sales LIMIT 5;


/* ------------------------------------------------------------
   2. CORE SQL QUERIES
   ------------------------------------------------------------ */

-- 2.1 SELECT, WHERE, ORDER BY
SELECT ordernumber, customername, sales, orderdate
FROM sales
WHERE country = 'USA'
ORDER BY sales DESC;

-- 2.2 GROUP BY, HAVING
SELECT productline, SUM(sales) AS total_sales
FROM sales
GROUP BY productline
HAVING SUM(sales) > 500000
ORDER BY total_sales DESC;

-- 2.3 Aggregate Functions
SELECT
    COUNT(DISTINCT ordernumber) AS total_orders,
    SUM(sales)                   AS total_revenue,
    ROUND(AVG(sales), 2)         AS average_order_value,
    MIN(sales)                   AS smallest_sale,
    MAX(sales)                   AS largest_sale
FROM sales;


/* ------------------------------------------------------------
   3. ADVANCED SQL CONCEPTS
   ------------------------------------------------------------ */

-- 3.1 Self-contained "join-like" aggregation across product lines and territory
SELECT
    productline,
    territory,
    SUM(sales) AS total_sales
FROM sales
GROUP BY productline, territory
ORDER BY productline, total_sales DESC;

-- 3.2 Subquery — Orders above the average order value
SELECT ordernumber, customername, sales
FROM sales
WHERE sales > (SELECT AVG(sales) FROM sales)
ORDER BY sales DESC;

-- 3.3 Subquery in SELECT — Compare each sale to the product line average
SELECT
    productline,
    sales,
    (SELECT AVG(sales) FROM sales s2 WHERE s2.productline = s1.productline) AS productline_avg_sales
FROM sales s1
LIMIT 20;

-- 3.4 Window Functions — RANK customers by total spend
SELECT
    customername,
    SUM(sales) AS total_spent,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS spend_rank
FROM sales
GROUP BY customername
ORDER BY spend_rank;

-- 3.5 ROW_NUMBER — Sequence of orders per customer
SELECT
    customername,
    ordernumber,
    orderdate,
    sales,
    ROW_NUMBER() OVER (PARTITION BY customername ORDER BY orderdate) AS order_sequence
FROM sales
ORDER BY customername, order_sequence;

-- 3.6 PARTITION BY — Rank product lines by sales within each territory
SELECT
    territory,
    productline,
    SUM(sales) AS total_sales,
    RANK() OVER (PARTITION BY territory ORDER BY SUM(sales) DESC) AS rank_in_territory
FROM sales
GROUP BY territory, productline
ORDER BY territory, rank_in_territory;


/* ------------------------------------------------------------
   4. BUSINESS PROBLEM SOLVING
   ------------------------------------------------------------ */

-- 4.1 Top-Performing Customers by Revenue
SELECT
    customername,
    country,
    SUM(sales) AS total_revenue,
    COUNT(DISTINCT ordernumber) AS number_of_orders
FROM sales
GROUP BY customername, country
ORDER BY total_revenue DESC
LIMIT 10;

-- 4.2 Top-Performing Products (Product Lines) by Revenue
SELECT
    productline,
    SUM(sales) AS total_revenue,
    SUM(quantityordered) AS total_units_sold
FROM sales
GROUP BY productline
ORDER BY total_revenue DESC;

-- 4.3 Revenue Trends Over Time (Yearly)
SELECT
    year_id,
    SUM(sales) AS yearly_revenue
FROM sales
GROUP BY year_id
ORDER BY year_id;

-- 4.4 Revenue Trends Over Time (Monthly across all years)
SELECT
    year_id,
    month_id,
    SUM(sales) AS monthly_revenue
FROM sales
GROUP BY year_id, month_id
ORDER BY year_id, month_id;

-- 4.5 Customer Purchasing Behavior — Deal Size Distribution
SELECT
    dealsize,
    COUNT(*) AS number_of_orders,
    SUM(sales) AS total_revenue,
    ROUND(AVG(sales), 2) AS average_sale_value
FROM sales
GROUP BY dealsize
ORDER BY total_revenue DESC;

-- 4.6 Top Revenue-Generating Countries
SELECT
    country,
    SUM(sales) AS total_revenue,
    COUNT(DISTINCT ordernumber) AS number_of_orders
FROM sales
GROUP BY country
ORDER BY total_revenue DESC;


/* ------------------------------------------------------------
   5. QUERY OPTIMIZATION
   ------------------------------------------------------------ */

-- 5.1 Indexing concepts
CREATE INDEX IF NOT EXISTS idx_sales_customername ON sales(customername);
CREATE INDEX IF NOT EXISTS idx_sales_country ON sales(country);
CREATE INDEX IF NOT EXISTS idx_sales_productline ON sales(productline);
CREATE INDEX IF NOT EXISTS idx_sales_orderdate ON sales(orderdate);

-- 5.2 Clean, readable query example
-- Goal: Top 5 countries by revenue with average deal size
SELECT
    country                                  AS country,
    COUNT(DISTINCT ordernumber)               AS total_orders,
    SUM(sales)                                AS total_revenue,
    ROUND(SUM(sales) / COUNT(DISTINCT ordernumber), 2) AS revenue_per_order
FROM sales
GROUP BY country
ORDER BY total_revenue DESC
LIMIT 5;


/* ============================================================
   END OF SCRIPT
   Prepared by: Gloria Ubah | AnalystLab Africa Internship — Batch B, 2026
   ============================================================ */
