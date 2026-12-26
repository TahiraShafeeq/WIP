-- ============================================================
--  PART A: INDEXES
-- ============================================================

-- Q1.
-- Write a query to create a non-clustered index on the
-- last_name column of sales.customers.
-- Then write a SELECT statement that would benefit from it.
-- Hint: Think about which queries filter by last name.

CREATE NONCLUSTERED INDEX IX_customers_last_name
ON sales.customers (last_name);
GO

-- SELECT query that benefits from IX_customers_last_name (Index Seek):
SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM sales.customers
WHERE last_name = 'Smith';
GO



-- Q2.
-- Create a composite index on sales.orders using
-- customer_id and order_date.
-- Write a query that filters on both columns and benefits
-- from this index.
-- Hint: Composite indexes work best when you filter on both columns.

CREATE NONCLUSTERED INDEX IX_orders_customer_date
ON sales.orders (customer_id, order_date);
GO

-- SELECT query that benefits from filtering on both columns:
SELECT
    order_id,
    customer_id,
    order_date,
    order_status
FROM sales.orders
WHERE customer_id = 1
  AND order_date >= '2016-01-01';
GO



-- Q3.
-- A teammate suggests adding a unique index on
-- sales.customers(phone_number).
-- What could go wrong with this?
-- What assumption must be true for this to be safe?
-- Hint: Think about duplicate or missing (NULL) values.

-- ANSWER:
-- What could go wrong:
--   1. Duplicate values: Multiple customers (e.g., family members or business
--      colleagues in the same household/office) may share the same phone number.
--      Creating the unique index will fail if duplicates already exist, and
--      future INSERT/UPDATE statements with a shared number will be rejected.
--   2. Missing (NULL) values: In SQL Server, a standard UNIQUE index allows
--      ONLY ONE NULL value. Because many customers in BikeStores have a NULL
--      phone number, creating a regular unique index will immediately fail
--      (unless you create a filtered unique index with WHERE phone IS NOT NULL).
--   Note: In the BikeStores sample database, the column is named 'phone'.
--
-- What assumption must be true for this to be safe:
--   Every customer must have their own unique phone number that is never
--   shared with another customer, AND either no customer can have a NULL
--   phone number (NOT NULL) or you must use a filtered unique index
--   (WHERE phone IS NOT NULL) to ignore missing values.



-- Q4.
-- Look at the columns below from a sales.orders table.
-- Decide which columns SHOULD have an index and which should NOT.
-- Explain your reasoning for each as a comment.
--
--   order_id     (Primary Key)
--   status       (only 3 values: Pending, Shipped, Delivered)
--   customer_id  (Foreign Key)
--   notes        (free text, rarely searched)

-- ANSWER:
--   order_id (Primary Key)     -> ALREADY INDEXED (YES, automatically).
--       SQL Server automatically creates a clustered index (usually) on a
--       Primary Key to enforce uniqueness and speed up direct lookups and joins.
--
--   status (3 values)          -> SHOULD NOT have a standard index.
--       It has very low cardinality (only 3 distinct values). SQL Server will
--       often ignore the index and do a table scan anyway because each value
--       matches a large percentage of the table. (Exception: a filtered index
--       if you frequently query a tiny subset, e.g., only 'Pending' orders.)
--
--   customer_id (Foreign Key)  -> SHOULD have an index.
--       SQL Server does NOT automatically index Foreign Keys. Indexing
--       customer_id greatly speeds up JOINs with sales.customers, queries
--       filtering orders by customer, and cascading deletes/updates.
--
--   notes (free text)          -> SHOULD NOT have a standard index.
--       It is rarely searched, and free-text/large string columns bloat index
--       size and slow down writes. Standard B-tree indexes also cannot optimize
--       leading-wildcard searches like LIKE '%keyword%'.



-- Q5.
-- Write the command to check existing indexes on production.products.
-- Then describe (as a comment) what the output columns tell you.
-- Hint: Use sp_helpindex.

EXEC sp_helpindex 'production.products';
GO

-- ANSWER (What the output columns tell you):
--   1. index_name        : The name of the index (e.g., PK__products__...).
--   2. index_description : The type and properties of the index, such as
--                          whether it is clustered or nonclustered, unique,
--                          and whether it enforces a primary key, plus the
--                          filegroup it resides on.
--   3. index_keys        : The column(s) included in the index key and their
--                          order (plus sort direction, e.g., (-) for DESC).



-- ============================================================
--  PART B: STORED PROCEDURES
-- ============================================================

-- Q6.
-- Create a stored procedure called sp_GetCustomerOrders
-- that accepts a @CustomerID parameter and returns all orders
-- for that customer showing: order_id, order_date, order_status.
-- Test it using EXEC after you create it.

CREATE OR ALTER PROCEDURE sales.sp_GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        order_id,
        order_date,
        order_status
    FROM sales.orders
    WHERE customer_id = @CustomerID
    ORDER BY order_date DESC;
END;
GO

-- Test Q6:
EXEC sales.sp_GetCustomerOrders @CustomerID = 1;
GO



-- Q7.
-- Modify sp_GetCustomerOrders from Q6 so that if no orders
-- are found for the given customer, it returns the message:
-- 'No orders found for this customer'
-- Hint: Use IF EXISTS or check @@ROWCOUNT.

CREATE OR ALTER PROCEDURE sales.sp_GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM sales.orders WHERE customer_id = @CustomerID)
    BEGIN
        SELECT
            order_id,
            order_date,
            order_status
        FROM sales.orders
        WHERE customer_id = @CustomerID
        ORDER BY order_date DESC;
    END
    ELSE
    BEGIN
        PRINT 'No orders found for this customer';
        -- Alternatively, return it as a result set:
        -- SELECT 'No orders found for this customer' AS message;
    END
END;
GO

-- Test Q7 (existing customer vs. non-existent customer):
EXEC sales.sp_GetCustomerOrders @CustomerID = 1;
EXEC sales.sp_GetCustomerOrders @CustomerID = 999999;
GO



-- Q8.
-- Create a stored procedure sp_ProductsByCategory that accepts:
--   @CategoryID  INT
--   @MaxPrice    DECIMAL(10,2)  with a default value of 9999
-- It should return all matching products ordered by price (low to high).
-- Hint: Use a default parameter value like you saw with @threshold.

CREATE OR ALTER PROCEDURE production.sp_ProductsByCategory
    @CategoryID INT,
    @MaxPrice   DECIMAL(10,2) = 9999
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        product_id,
        product_name,
        category_id,
        model_year,
        list_price
    FROM production.products
    WHERE category_id = @CategoryID
      AND list_price <= @MaxPrice
    ORDER BY list_price ASC;
END;
GO

-- Test Q8 (with default @MaxPrice and with explicit @MaxPrice):
EXEC production.sp_ProductsByCategory @CategoryID = 1;
EXEC production.sp_ProductsByCategory @CategoryID = 1, @MaxPrice = 500.00;
GO



-- ============================================================
--  PART C: MIXED / THINK QUESTIONS
-- ============================================================

-- Q9.
-- You have a sales.orders table with 2 million rows.
-- A stored procedure filters by store_id and order_date.
-- It runs very slowly.
-- What TWO things would you do to fix it, and why?
-- Hint: Think about both indexes and procedure logic.

-- ANSWER:
--   1. Add a composite non-clustered index on (store_id, order_date)
--      (optionally with INCLUDE for the other selected columns).
--      Why: With 2 million rows, SQL Server is likely doing a full table/
--      clustered index scan. Putting store_id first (equality filter) and
--      order_date second (range filter) lets SQL Server perform a fast
--      Index Seek directly to the matching rows.
--
--   2. Check and optimize the stored procedure logic (make sure queries are
--      SARGable, select only needed columns, and avoid parameter sniffing
--      issues).
--      Why: Wrapping order_date in a function like YEAR(order_date) = 2024
--      prevents SQL Server from using the index—replace it with a range
--      filter like order_date >= '2024-01-01' AND order_date < '2025-01-01'.
--      Also avoid SELECT * to reduce I/O, and if parameter values vary
--      wildly across stores/dates, consider OPTION (RECOMPILE) or local
--      variables to prevent a bad cached execution plan.



-- Q10.
-- A junior developer creates indexes on EVERY column of a table
-- to "make everything faster".
-- Write a short explanation (3-5 sentences) of why this is
-- actually a bad idea.
-- Hint: Think about how INSERT, UPDATE, and DELETE are affected.

-- ANSWER:
--   Creating an index on every column slows down write operations because
--   every time a row is inserted, updated, or deleted, SQL Server must also
--   update every single index that contains that column. This adds extra CPU,
--   I/O, and locking overhead, which hurts overall database performance.
--   Indexes also consume significant extra disk space and memory (buffer pool)
--   that could be used to cache actual table data. Instead, you should only
--   index columns that are frequently used in WHERE, JOIN, GROUP BY, or
--   ORDER BY clauses.

