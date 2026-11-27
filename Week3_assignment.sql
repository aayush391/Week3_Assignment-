------------Week 3 Assignment-------------
-----Question 1---------
CREATE TABLE sales_lines(
	sale_id INT PRIMARY KEY,
	sale_date DATE,
	category VARCHAR(50),
	amount DECIMAL(10,2)
	);
INSERT INTO sales_lines(sale_id,sale_date,category,amount)
	VALUES
(1, '2025-01-15', 'Electronics', 5000),
(2, '2025-02-20', 'Stationery', 800),
(3, '2025-04-03', 'Electronics', 7000),
(4, '2025-05-11', 'Home', 2500),
(5, '2025-06-30', 'Stationery', 600),
(6, '2025-07-19', 'Electronics', 6500),
(7, '2025-08-08', 'Home', 3000),
(8, '2025-10-01', 'Electronics', 9000),
(9, '2025-11-15', 'Stationery', 1200),
(10, '2025-12-24', 'Home', 4000),
(11, '2025-12-26', 'Electronics', 1000);
CREATE TABLE category_budget(
category VARCHAR(50) PRIMARY KEY,
Q1 DECIMAL(10,2),
Q2 DECIMAL(10,2),
Q3 DECIMAL(10,2),
Q4 DECIMAL(10,2)
);
INSERT INTO category_budget(category, Q1, Q2, Q3, Q4)
     VALUES
('Electronics', 6000, 6000, 7000, 10000),
('Home', 1000, 2000, 3000, 4000),
('Stationery', 1000, 1000, 500, 1500);
SELECT *FROM sales_lines;
SELECT *FROM category_budget;
SELECT
    category,
    SUM(CASE
        WHEN DATEPART(QUARTER, sale_date) = 1
        THEN amount ELSE 0
    END) AS Q1,
    SUM(CASE
        WHEN DATEPART(QUARTER, sale_date) = 2
        THEN amount ELSE 0
    END) AS Q2,
    SUM(CASE
        WHEN DATEPART(QUARTER, sale_date) = 3
        THEN amount ELSE 0
    END) AS Q3,
    SUM(CASE
        WHEN DATEPART(QUARTER, sale_date) = 4
        THEN amount ELSE 0
    END) AS Q4,
    SUM(amount) AS total
FROM sales_lines
WHERE YEAR(sale_date) = 2025
GROUP BY category
ORDER BY category;
SELECT
    category,
    quarter,
    budget
FROM category_budget
UNPIVOT
(
    budget FOR quarter IN
    (Q1, Q2, Q3, Q4)
) AS U
ORDER BY category, quarter;
WITH ActualSales AS
(
    SELECT
        category,
        'Q' + CAST(DATEPART(QUARTER, sale_date) AS VARCHAR(1))
        AS quarter,
        SUM(amount) AS actual
    FROM sales_lines
    WHERE YEAR(sale_date) = 2025
    GROUP BY
        category,
        DATEPART(QUARTER, sale_date)
),
BudgetData AS
(
    SELECT
        category,
        quarter,
        budget
    FROM category_budget
    UNPIVOT
    (
        budget FOR quarter IN
        (Q1, Q2, Q3, Q4)
    ) AS U
)
SELECT
    B.category,
    B.quarter,
    COALESCE(A.actual, 0) AS actual,
    B.budget,
    COALESCE(A.actual, 0) - B.budget AS variance
FROM BudgetData B
LEFT JOIN ActualSales A
    ON B.category = A.category
    AND B.quarter = A.quarter
ORDER BY
    B.category,
    B.quarter;

-----question 2-----
CREATE TABLE product_master
(
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    price DECIMAL(10,2),
    is_active BIT
);
INSERT INTO product_master
(product_id, product_name, price, is_active)
VALUES
('P1', 'Wireless Mouse', 799, 1),
('P2', 'USB-C Hub', 1999, 1),
('P3', 'Notebook A5', 120, 1),
('P4', 'Gel Pen Pack', 250, 1);
CREATE TABLE product_staging
(
    product_id VARCHAR(10),
    product_name VARCHAR(100),
    price DECIMAL(10,2),
    is_deleted CHAR(1)
);
INSERT INTO product_staging
(product_id, product_name, price, is_deleted)
VALUES
('P2', 'USB-C Hub 7-in-1', 2199, 'N'),
('P3', 'Notebook A5', 120, 'N'),
('P4', 'Gel Pen Pack', 250, 'Y'),
('P5', 'Desk Lamp', 1499, 'N'),
('P6', 'Water Bottle', 499, 'N');
SELECT * FROM product_master;
SELECT * FROM product_staging;
MERGE product_master AS Target
USING product_staging AS Source
ON Target.product_id = Source.product_id
WHEN MATCHED
    AND Source.is_deleted = 'Y'
THEN
    DELETE
WHEN MATCHED
    AND Source.is_deleted = 'N'
    AND
    (
        Target.product_name <> Source.product_name
        OR Target.price <> Source.price
    )
THEN
    UPDATE SET
        Target.product_name = Source.product_name,
        Target.price = Source.price
WHEN NOT MATCHED BY TARGET
    AND Source.is_deleted = 'N'
THEN
    INSERT
    (
        product_id,
        product_name,
        price,
        is_active
    )
    VALUES
    (
        Source.product_id,
        Source.product_name,
        Source.price,
        1
    )
OUTPUT
    COALESCE(inserted.product_id, deleted.product_id) AS product_id,
    $action AS action;
SELECT *FROM product_master
ORDER BY product_id;

---------question 3---------
CREATE TABLE CustomerDim
(
    CustomerID INT,
    CustomerName VARCHAR(100),
    [Address] VARCHAR(200),
    EffectiveStartDate DATE,
    EffectiveEndDate DATE,
    IsCurrent BIT
);
INSERT INTO CustomerDim
(
    CustomerID,
    CustomerName,
    [Address],
    EffectiveStartDate,
    EffectiveEndDate,
    IsCurrent
)
VALUES
(1, 'John Doe', '123 Main St', '2023-01-01', '9999-12-31', 1),
(2, 'Alice Johnson', '456 Elm St', '2023-01-01', '9999-12-31', 1),
(3, 'Bob Smith', '789 Oak St', '2023-01-01', '9999-12-31', 1);
SELECT * FROM CustomerDim;
GO
CREATE TRIGGER trg_dim
ON CustomerDim
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    UPDATE CD
    SET
        CD.EffectiveEndDate = DATEADD(DAY, -1, @Today),
        CD.IsCurrent = 0

    FROM CustomerDim CD

    INNER JOIN inserted I
        ON CD.CustomerID = I.CustomerID

    WHERE
        CD.IsCurrent = 1
        AND
        (
            CD.[Address] <> I.[Address]
            OR (CD.[Address] IS NULL AND I.[Address] IS NOT NULL)
            OR (CD.[Address] IS NOT NULL AND I.[Address] IS NULL)
        );

    INSERT INTO CustomerDim
    (
        CustomerID,
        CustomerName,
        [Address],
        EffectiveStartDate,
        EffectiveEndDate,
        IsCurrent
    )
    SELECT
        I.CustomerID,
        I.CustomerName,
        I.[Address],
        @Today,
        '9999-12-31',
        1
    FROM inserted I
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM CustomerDim CD
        WHERE
            CD.CustomerID = I.CustomerID
            AND CD.IsCurrent = 1
    );
END;
INSERT INTO CustomerDim
(
    CustomerID,
    CustomerName,
    [Address]
)
VALUES
(1, 'John Doe', 'Ajmer'),
(4, 'David Richard', 'Mumbai'),
(3, 'Bob Smith', 'Chennai'),
(5, 'Eva Dsouza', 'Mumbai');
SELECT
    CustomerID,
    CustomerName,
    [Address],
    EffectiveStartDate,
    EffectiveEndDate,
    IsCurrent
FROM CustomerDim
ORDER BY CustomerID, EffectiveStartDate;

------------question 4------------
CREATE TABLE sales_big
(
    order_id INT PRIMARY KEY,
    customer_id VARCHAR(6),
    order_date DATE,
    amount DECIMAL(10,2)
);
WITH Numbers AS
(
    SELECT TOP (500000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects A
    CROSS JOIN sys.all_objects B
)
INSERT INTO sales_big
(
    order_id,
    customer_id,
    order_date,
    amount
)
SELECT
    rn,
    'C' + RIGHT('0000' + CAST((rn - 1) % 5000 AS VARCHAR(4)), 4),
    DATEADD(DAY, (rn - 1) % 1095, '20230101'),
    ((rn * 37) % 5000) + 99
FROM Numbers;
SELECT COUNT(*) AS total_records
FROM sales_big;
SELECT TOP 10 *FROM sales_big
ORDER BY order_id;
SELECT order_id, order_date, amount
FROM dbo.sales_big
WHERE customer_id = 'C0042'
AND order_date >= '2025-03-01'
AND order_date < '2025-04-01';
CREATE NONCLUSTERED INDEX IX_sales_big_customer_date
ON sales_big (customer_id, order_date)
INCLUDE (amount);
SELECT order_id, order_date, amount
FROM dbo.sales_big
WHERE customer_id = 'C0042'
AND order_date >= '2025-03-01'
AND order_date < '2025-04-01';
SET STATISTICS IO ON;
SELECT order_id, order_date, amount
FROM dbo.sales_big
WHERE customer_id = 'C0042'
AND order_date >= '2025-03-01'
AND order_date < '2025-04-01';
SET STATISTICS IO OFF;
CREATE TABLE performance_results
(
    Run VARCHAR(20),
    Main_Operator VARCHAR(50),
    Rows_Read BIGINT
);
INSERT INTO performance_results
(Run, Main_Operator, Rows_Read)
VALUES
('Before', 'Clustered Index Scan', 500000),
('After', 'Index Seek', 0);
SELECT * FROM performance_results;
