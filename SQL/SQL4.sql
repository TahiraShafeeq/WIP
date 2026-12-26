================================================================================
-- SECTION A: DATA TYPES & CONSTRAINTS (Conceptual Questions)
-- ================================================================================

-- Q1: What data type would you use for a product's weight (e.g., 2.5 kg)?
-- ANSWER: DECIMAL(6, 2) or DECIMAL(5, 2) (for example, up to 999.99 kg).
-- Note on your draft: DECIMAL(5, 3) holds 5 TOTAL digits with 3 after the decimal point
-- (max value is 99.999, NOT 12345.999 — that would require DECIMAL(8, 3)).
-- DECIMAL is preferred over FLOAT because it stores exact numeric values without rounding errors.


-- Q2: In the sales.stores table, the zip_code is VARCHAR(5). Why not use INT?
-- ANSWER:
--   1. Preserves leading zeros: Zip codes like '07001' would become 7001 if stored as INT.
--   2. No arithmetic needed: Zip codes are identifiers, not quantities you sum or average.
--   3. Future flexibility: Easily accommodates alphanumeric or hyphenated codes (e.g., '90210-1234' or Canadian/UK postal codes) if expanded.


-- Q3: Look at sales.orders.order_status. The comment says 1=Pending, 2=Processing, 3=Rejected, 4=Completed.
--     Is TINYINT a good choice? Why not use INT?
-- ANSWER:
--   Yes, TINYINT is a great choice. TINYINT stores whole numbers from 0 to 255 and takes only 1 byte
--   of storage per row, whereas INT takes 4 bytes per row (saving 75% storage on that column across
--   millions of orders and improving index performance).


-- Q4: If you add a CHECK constraint that rating must be BETWEEN 1 AND 5, what happens if you try to INSERT rating = 0?
-- ANSWER:
--   SQL Server rejects the INSERT statement, rolls it back, and throws a constraint violation error
--   (Error 547: "The INSERT statement conflicted with the CHECK constraint..."). The row is NOT inserted.


-- Q5: Why does sales.staffs have UNIQUE constraint on email but not on phone?
-- ANSWER:
--   1. Email is used as a unique personal identifier (e.g., for logins and notifications) and every staff
--      member has their own unique email address.
--   2. Phone numbers can be shared (e.g., multiple staff members sharing a store landline or desk phone),
--      or a staff member might not have a direct phone number (NULL).



-- ================================================================================
-- SECTION B: DDL (CREATE, ALTER, DROP)
-- ================================================================================

-- Q6: Create a new table called sales.loyalty_programs with the following columns:
--     - program_id (INT, auto-increment starting 1, PRIMARY KEY)
--     - program_name (VARCHAR(100), NOT NULL, UNIQUE)
--     - discount_rate (DECIMAL(3,2), NOT NULL, DEFAULT 0.05, CHECK between 0.00 and 0.50)
--     - start_date (DATE, NOT NULL, DEFAULT GETDATE())
--     - end_date (DATE, NULL)
-- Note: Fixed end_date to allow NULL and added PRIMARY KEY constraint on program_id.
CREATE TABLE sales.loyalty_programs (
    program_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    program_name VARCHAR(100) NOT NULL UNIQUE,
    discount_rate DECIMAL(3,2) NOT NULL
        CONSTRAINT DF_loyalty_discount DEFAULT 0.05
        CONSTRAINT CK_loyalty_discount CHECK (discount_rate BETWEEN 0.00 AND 0.50),
    start_date DATE NOT NULL DEFAULT GETDATE(),
    end_date DATE NULL
);
GO


-- Q7: Add a new column 'loyalty_program_id' (INT, NULL) to the sales.customers table.
ALTER TABLE sales.customers
ADD loyalty_program_id INT NULL;
GO


-- Q8: Add a FOREIGN KEY constraint to sales.customers.loyalty_program_id that references
--     sales.loyalty_programs.program_id.
ALTER TABLE sales.customers
ADD CONSTRAINT FK_customers_loyalty_program
    FOREIGN KEY (loyalty_program_id)
    REFERENCES sales.loyalty_programs (program_id);
GO


-- Q9: Change the data type of sales.customers.zip_code from VARCHAR(5) to VARCHAR(10).
ALTER TABLE sales.customers
ALTER COLUMN zip_code VARCHAR(10);
GO


-- Q10: Drop the column 'birth_date' from sales.customers (first add it if it doesn't exist, then drop it).
IF COL_LENGTH('sales.customers', 'birth_date') IS NULL
BEGIN
    ALTER TABLE sales.customers
    ADD birth_date DATE NULL;
END
GO

ALTER TABLE sales.customers
DROP COLUMN birth_date;
GO


-- Q11: Create a new table production.product_reviews with appropriate columns and constraints:
--      - review_id (PK, auto-increment)
--      - product_id (FK to production.products)
--      - customer_id (FK to sales.customers)
--      - rating (TINYINT, 1-5)
--      - review_text (VARCHAR(1000))
--      - review_date (DATE, default today)
CREATE TABLE production.product_reviews (
    review_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    product_id INT NOT NULL,
    customer_id INT NOT NULL,
    rating TINYINT NOT NULL
        CONSTRAINT CK_product_reviews_rating CHECK (rating BETWEEN 1 AND 5),
    review_text VARCHAR(1000) NULL,
    review_date DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT FK_product_reviews_products
        FOREIGN KEY (product_id) REFERENCES production.products (product_id),
    CONSTRAINT FK_product_reviews_customers
        FOREIGN KEY (customer_id) REFERENCES sales.customers (customer_id)
);
GO



-- ================================================================================
-- SECTION C: INSERT STATEMENTS
-- ================================================================================

-- Q12: Insert a new brand called 'Santa Cruz' into production.brands.
-- Note: brand_id is an IDENTITY column, so you do NOT need IDENTITY_INSERT ON.
-- Also removed your draft's (9, 'Trek') since 'Trek' already exists as brand_id 9.
INSERT INTO production.brands (brand_name)
VALUES ('Santa Cruz');
GO


-- Q13: Insert three new categories at once: 'Mountain', 'Road', 'Hybrid'.
INSERT INTO production.categories (category_name)
VALUES
    ('Mountain'),
    ('Road'),
    ('Hybrid');
GO


-- Q14: Insert a new product with the following details:
--      product_name = 'Santa Cruz Bronson'
--      brand_id = (the brand_id of 'Santa Cruz' from Q12)
--      category_id = (category_id of 'Mountain' from Q13)
--      model_year = 2025
--      list_price = 4299.99
INSERT INTO production.products (product_name, brand_id, category_id, model_year, list_price)
VALUES (
    'Santa Cruz Bronson',
    (SELECT brand_id FROM production.brands WHERE brand_name = 'Santa Cruz'),
    (SELECT category_id FROM production.categories WHERE category_name = 'Mountain'),
    2025,
    4299.99
);
GO


-- Q15: Copy all customers from California (state = 'CA') into a new table called sales.ca_customers_backup.
--      (Create the table first with the same structure as sales.customers)
SELECT *
INTO sales.ca_customers_backup
FROM sales.customers
WHERE state = 'CA';
GO



-- ================================================================================
-- SECTION D: UPDATE STATEMENTS
-- ================================================================================

-- Q16: Update the phone number of customer with customer_id = 10 to '(555) 123-4567'.
UPDATE sales.customers
SET phone = '(555) 123-4567'
WHERE customer_id = 10;
GO


-- Q17: Increase the list price of all products in the 'Road' category by 8%.
UPDATE p
SET p.list_price = CAST(ROUND(p.list_price * 1.08, 2) AS DECIMAL(10, 2))
FROM production.products p
INNER JOIN production.categories c
    ON p.category_id = c.category_id
WHERE c.category_name = 'Road';
GO


-- Q18: Mark all orders that have status = 4 (Completed) and shipped_date IS NULL
--      to set shipped_date = order_date + 3 days.
UPDATE sales.orders
SET shipped_date = DATEADD(DAY, 3, order_date)
WHERE order_status = 4
  AND shipped_date IS NULL;
GO


-- Q19: Set the manager_id of all staffs working at store_id = 1 to staff_id = 5
--      (assume staff_id 5 is the manager of that store).
UPDATE sales.staffs
SET manager_id = 5
WHERE store_id = 1
  AND staff_id <> 5; -- Prevents setting the manager as their own manager
GO


-- Q20: Update the discount for order_items where order_id = 100 and item_id = 2 to 0.15 (15%).
UPDATE sales.order_items
SET discount = 0.15
WHERE order_id = 100
  AND item_id = 2;
GO



-- ================================================================================
-- SECTION E: DELETE STATEMENTS
-- ================================================================================

-- Q21: Delete the brand 'Santa Cruz' you inserted in Q12.
-- Note: First delete any product referencing 'Santa Cruz' (from Q14) to avoid FK constraint error.
DELETE FROM production.products
WHERE product_name = 'Santa Cruz Bronson'
  AND brand_id = (SELECT brand_id FROM production.brands WHERE brand_name = 'Santa Cruz');

DELETE FROM production.brands
WHERE brand_name = 'Santa Cruz';
GO


-- Q22: Delete all order_items that have quantity = 0.
DELETE FROM sales.order_items
WHERE quantity = 0;
GO


-- Q23: Delete all customers who have never placed an order (use subquery with NOT EXISTS).
DELETE FROM sales.customers
WHERE NOT EXISTS (
    SELECT 1
    FROM sales.orders o
    WHERE o.customer_id = sales.customers.customer_id
);
GO


-- Q24: Delete all products that have list_price > 10000 and model_year < 2020.
DELETE FROM production.products
WHERE list_price > 10000
  AND model_year < 2020;
GO


-- Q25: Delete the loyalty_programs table you created in Q6 (clean up).
-- Note: Drop the FK constraint and column on sales.customers first so DROP TABLE succeeds.
IF EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_customers_loyalty_program'
)
BEGIN
    ALTER TABLE sales.customers
    DROP CONSTRAINT FK_customers_loyalty_program;
END
GO

IF COL_LENGTH('sales.customers', 'loyalty_program_id') IS NOT NULL
BEGIN
    ALTER TABLE sales.customers
    DROP COLUMN loyalty_program_id;
END
GO

DROP TABLE IF EXISTS sales.loyalty_programs;
GO



-- ================================================================================
-- SECTION F: COMBINED & CHALLENGE QUESTIONS
-- ================================================================================

-- Q26: Write a single transaction that:
--      1. Creates a new store called 'Downtown LA'
--      2. Adds 3 new staff members to that store
--      3. Inserts 100 units of product_id = 1 into stocks for that store
--      (ROLLBACK if any step fails)
BEGIN TRY
    BEGIN TRANSACTION;

    -- 1. Create the new store
    INSERT INTO sales.stores (store_name, phone, email, street, city, state, zip_code)
    VALUES ('Downtown LA', '(213) 555-0199', 'downtownla@bikes.shop', '100 Main St', 'Los Angeles', 'CA', '90012');

    DECLARE @NewStoreID INT = SCOPE_IDENTITY();

    -- 2. Add 3 new staff members to that store
    INSERT INTO sales.staffs (first_name, last_name, email, phone, active, store_id, manager_id)
    VALUES
        ('Alex',   'Rivera', 'alex.rivera@bikes.shop',   '(213) 555-0101', 1, @NewStoreID, NULL),
        ('Jordan', 'Lee',    'jordan.lee@bikes.shop',    '(213) 555-0102', 1, @NewStoreID, NULL),
        ('Taylor', 'Kim',    'taylor.kim@bikes.shop',    '(213) 555-0103', 1, @NewStoreID, NULL);

    -- 3. Insert 100 units of product_id = 1 into stocks for that store
    INSERT INTO production.stocks (store_id, product_id, quantity)
    VALUES (@NewStoreID, 1, 100);

    COMMIT TRANSACTION;
    PRINT 'Transaction committed successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
    PRINT 'Transaction rolled back due to error: ' + @ErrMsg;
END CATCH;
GO


-- Q27: Change the schema of sales.order_items: add a new column 'tax_amount' DECIMAL(8,2) DEFAULT 0.00,
--      then update it to be (list_price * quantity * discount * 0.08) for all existing rows.
ALTER TABLE sales.order_items
ADD tax_amount DECIMAL(8,2) NOT NULL
    CONSTRAINT DF_order_items_tax_amount DEFAULT 0.00;
GO

UPDATE sales.order_items
SET tax_amount = CAST(ROUND(list_price * quantity * discount * 0.08, 2) AS DECIMAL(8,2));
GO


-- Q28: Identify and delete duplicate email addresses in sales.customers (keeping the smallest customer_id).
WITH DuplicateEmails AS (
    SELECT
        customer_id,
        email,
        ROW_NUMBER() OVER (PARTITION BY email ORDER BY customer_id ASC) AS rn
    FROM sales.customers
)
DELETE FROM DuplicateEmails
WHERE rn > 1;
GO


-- Q29: Archive all orders from year 2020 or older:
--      Insert them into a new table sales.orders_archive, then delete from sales.orders.
--      (Note: To delete parent rows in sales.orders safely, matching child rows in sales.order_items
--       must be deleted or archived first if an FK constraint exists.)
SELECT *
INTO sales.orders_archive
FROM sales.orders
WHERE YEAR(order_date) <= 2020;
GO

DELETE oi
FROM sales.order_items oi
INNER JOIN sales.orders o
    ON oi.order_id = o.order_id
WHERE YEAR(o.order_date) <= 2020;

DELETE FROM sales.orders
WHERE YEAR(order_date) <= 2020;
GO


-- Q30: Add a CHECK constraint to production.products ensuring list_price >= 0
--      AND model_year BETWEEN 1900 AND YEAR(GETDATE())+1.
ALTER TABLE production.products
ADD CONSTRAINT CK_products_price_and_year
    CHECK (list_price >= 0 AND model_year BETWEEN 1900 AND YEAR(GETDATE()) + 1);
GO

-- ================================================================================
