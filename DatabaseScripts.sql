-- Create the database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'MusicShop')
BEGIN
    CREATE DATABASE MusicShop;
END
GO

USE MusicShop;
GO-- Create tables
DROP TABLE IF EXISTS OrderDetails;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Categories;
DROP TABLE IF EXISTS Suppliers;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS OrderChangeLog;

-- Create Customers Table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Address VARCHAR(100) NULL,
    City VARCHAR(50) NULL,
    Country VARCHAR(50) NULL,
    Date DATE NULL
);

-- Create Suppliers Table
CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY IDENTITY(1,1),
    CompanyName VARCHAR(100),
    ContactName VARCHAR(50) NULL,
    ContactEmail VARCHAR(100) NULL,
    ContactPhone VARCHAR(15) NULL,
    Address VARCHAR(100) NULL,
    City VARCHAR(50) NULL,
    Country VARCHAR(50) NULL
);

-- Create Categories Table
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName VARCHAR(50),
    Description TEXT
);

-- Create Products Table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName VARCHAR(100),
    CategoryID INT,
    Brand VARCHAR(50) NULL,
    SupplierID INT,
    Price DECIMAL(10, 2),
    StockQuantity INT,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

-- Create Orders Table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT,
    OrderDate DATE,
    TotalAmount DECIMAL(10, 2),
    Status VARCHAR(20),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Create OrderDetails Table
CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT,
    ProductID INT,
    Quantity INT,
    UnitPrice DECIMAL(10, 2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Create Employees Table
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY IDENTITY(1,1),
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Address VARCHAR(100) NULL,
    City VARCHAR(50) NULL,
    Country VARCHAR(50) NULL,
    Position VARCHAR(50),
    Salary DECIMAL(10, 2)
);

-- Create Inventory Table
CREATE TABLE Inventory (
    InventoryID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT,
    QuantityInStock INT,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Create Indexes
CREATE INDEX idx_customer_lastname ON Customers (LastName);
CREATE INDEX idx_supplier_companyname ON Suppliers (CompanyName);
CREATE INDEX idx_category_categoryname ON Categories (CategoryName);
CREATE INDEX idx_product_productname ON Products (ProductName);
CREATE INDEX idx_order_orderdate ON Orders (OrderDate);
CREATE INDEX idx_employee_fullname ON Employees (FirstName, LastName);

-- Insert sample data into tables
-- Customers content
INSERT INTO Customers (FirstName, LastName, Address, City, Country, Date) VALUES
('John', 'Doe', '123 Elm St', 'Springfield', 'USA', '2022-01-15'),
('Jane', 'Smith', '456 Oak St', 'Shelbyville', 'USA', '2022-03-22'),
('Jim', 'Beam', '789 Maple St', 'Capital City', 'USA', '2022-05-30');

-- Suppliers content
INSERT INTO Suppliers (CompanyName, ContactName, ContactEmail, ContactPhone, Address, City, Country) VALUES
('Yamaha', 'Alice Johnson', 'alice@yamaha.com', '123-456-7890', '123 Yamaha Rd', 'Los Angeles', 'USA'),
('Fender', 'Bob Brown', 'bob@fender.com', '234-567-8901', '456 Fender Ave', 'Corona', 'USA'),
('Gibson', 'Charlie Davis', 'charlie@gibson.com', '345-678-9012', '789 Gibson Blvd', 'Nashville', 'USA');

-- Categories content
INSERT INTO Categories (CategoryName, Description) VALUES
('Instruments', 'Musical instruments like guitars, drums, etc.'),
('Accessories', 'Musical accessories like picks, strings, etc.'),
('Sheet Music', 'Printed music sheets for various instruments.');

-- Products content
INSERT INTO Products (ProductName, CategoryID, Brand, SupplierID, Price, StockQuantity) VALUES
('Acoustic Guitar', 1, 'Yamaha', 1, 299.99, 10),
('Electric Guitar', 1, 'Fender', 2, 499.99, 5),
('Drum Set', 1, 'Gibson', 3, 799.99, 2),
('Guitar Pick', 2, NULL, 2, 0.99, 100),
('Sheet Music - Beethoven', 3, NULL, 3, 19.99, 50);

-- Orders content
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount, Status) VALUES
(1, '2024-06-01', 299.99, 'Completed'),
(2, '2024-06-10', 519.96, 'Shipped'),
(3, '2024-06-12', 819.98, 'Shipped'),
(3, '2024-06-13', 39.98, 'Pending');

-- OrderDetails content
INSERT INTO OrderDetails (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1, 1, 299.99),
(2, 2, 1, 499.99),
(2, 4, 20, 0.99),
(3, 3, 1, 799.99),
(3, 5, 1, 19.99),
(4, 5, 2, 19.99);


-- Employees content
INSERT INTO Employees (FirstName, LastName, Address, City, Country, Position, Salary) VALUES
('Alice', 'Green', '123 Pine St', 'Springfield', 'USA', 'Manager', 60000.00),
('Bob', 'White', '456 Birch St', 'Shelbyville', 'USA', 'Sales Associate', 40000.00),
('Charlie', 'Black', '789 Cedar St', 'Capital City', 'USA', 'Technician', 45000.00);

-- Inventory content
INSERT INTO Inventory (ProductID, QuantityInStock) VALUES
(1, 10),
(2, 5),
(3, 2),
(4, 100),
(5, 50);

-- Create VIEWS
DROP VIEW IF EXISTS OrderDetailsView;
DROP VIEW IF EXISTS HighValueOrdersView;
DROP VIEW IF EXISTS ExpensiveProductsView;
GO

CREATE VIEW OrderDetailsView AS
SELECT od.OrderDetailID, od.OrderID, od.ProductID, od.Quantity, od.UnitPrice,
       p.ProductName, p.Brand, c.CategoryName, s.CompanyName
FROM OrderDetails od
JOIN Products p ON od.ProductID = p.ProductID
JOIN Categories c ON p.CategoryID = c.CategoryID
JOIN Suppliers s ON p.SupplierID = s.SupplierID;
GO

CREATE VIEW HighValueOrdersView AS
SELECT OrderID, CustomerID, OrderDate, TotalAmount, Status
FROM Orders
WHERE TotalAmount BETWEEN 500 AND 1000
UNION
SELECT OrderID, CustomerID, OrderDate, TotalAmount, Status
FROM Orders
WHERE Status = 'Completed';
GO

CREATE VIEW ExpensiveProductsView AS
SELECT ProductID, ProductName, CategoryID, Price, StockQuantity
FROM Products
WHERE Price > (SELECT AVG(Price) FROM Products);
GO

--Create script for back up
DROP PROCEDURE IF EXISTS BackupAndManageRetention;
GO

CREATE PROCEDURE BackupAndManageRetention
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @BackupDir NVARCHAR(255) = 'C:\Users\PC\Desktop\SQL\project';
    DECLARE @BackupFileCount INT;

    -- Backup the database
    DECLARE @BackupName NVARCHAR(255);
    SET @BackupName = @BackupDir + '\MusicShop_' + REPLACE(CONVERT(NVARCHAR(20), GETDATE(), 112), '-', '') + '.bak';
    BACKUP DATABASE [MusicShop] TO DISK = @BackupName;

    -- Get the number of backup files
    SELECT @BackupFileCount = COUNT(*)
    FROM msdb..backupmediafamily
    WHERE physical_device_name = @BackupName;

    -- If more than 30 backup files, delete the oldest one
    IF @BackupFileCount > 30
    BEGIN
        ;WITH BackupFiles AS (
            SELECT physical_device_name,
                   ROW_NUMBER() OVER (ORDER BY family_sequence_number ASC) AS rn
            FROM msdb..backupmediafamily
            WHERE physical_device_name = @BackupName
        )
        DELETE FROM BackupFiles
        WHERE rn <= (@BackupFileCount - 30);
    END;
END;
GO

-- Create 3 selected procedures

IF OBJECT_ID('dbo.GetCustomerOrders', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetCustomerOrders;
GO

CREATE PROCEDURE GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT o.OrderID, o.OrderDate, o.TotalAmount, o.Status, 
           od.OrderDetailID, od.ProductID, od.Quantity, od.UnitPrice,
           p.ProductName
    FROM Orders o
    JOIN OrderDetails od ON o.OrderID = od.OrderID
    JOIN Products p ON od.ProductID = p.ProductID
    WHERE o.CustomerID = @CustomerID;
END;
GO

IF OBJECT_ID('dbo.UpdateProductStock', 'P') IS NOT NULL
    DROP PROCEDURE dbo.UpdateProductStock;
GO

CREATE PROCEDURE UpdateProductStock
    @ProductID INT,
    @Quantity INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Products
    SET StockQuantity = @Quantity
    WHERE ProductID = @ProductID;
END;
GO

IF OBJECT_ID('dbo.GetHighValueOrders', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetHighValueOrders;
GO

CREATE PROCEDURE GetHighValueOrders
    @AmountThreshold DECIMAL(10, 2)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT o.OrderID, o.CustomerID, o.OrderDate, o.TotalAmount, o.Status,
           c.FirstName, c.LastName
    FROM Orders o
    JOIN Customers c ON o.CustomerID = c.CustomerID
    WHERE o.TotalAmount > @AmountThreshold;
END;
GO

-- Get orders for a specific customer
EXEC GetCustomerOrders @CustomerID = 1;

-- Update stock for a specific product
EXEC UpdateProductStock @ProductID = 2, @Quantity = 20;

-- Get high value orders above a certain amount
EXEC GetHighValueOrders @AmountThreshold = 500.00;


-- Create 3 triggers
-- trigger 1
DROP TRIGGER IF EXISTS trg_LogOrderChanges;
GO

CREATE TRIGGER trg_LogOrderChanges
ON Orders
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(TotalAmount) OR UPDATE(Status)
    BEGIN
        INSERT INTO OrderChangeLog (OrderID, ChangeDate, OldTotalAmount, NewTotalAmount, OldStatus, NewStatus)
        SELECT 
            d.OrderID,
            GETDATE(),
            d.TotalAmount AS OldTotalAmount,
            i.TotalAmount AS NewTotalAmount,
            d.Status AS OldStatus,
            i.Status AS NewStatus
        FROM deleted d
        INNER JOIN inserted i ON d.OrderID = i.OrderID;
    END
END;
GO

-- Create the table to store the log entries
DROP TABLE IF EXISTS OrderChangeLog;
GO

CREATE TABLE OrderChangeLog (
    LogID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT,
    ChangeDate DATETIME,
    OldTotalAmount DECIMAL(10, 2),
    NewTotalAmount DECIMAL(10, 2),
    OldStatus VARCHAR(20),
    NewStatus VARCHAR(20)
);
GO

-- trigger 2
DROP TRIGGER IF EXISTS trg_UpdateInventory;
GO

CREATE TRIGGER trg_UpdateInventory
ON OrderDetails
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Inventory
    SET QuantityInStock = QuantityInStock - i.Quantity
    FROM Inventory inv
    INNER JOIN inserted i ON inv.ProductID = i.ProductID;
END;
GO


-- trigger 3
DROP TRIGGER IF EXISTS trg_PreventProductDeletion;
GO

CREATE TRIGGER trg_PreventProductDeletion
ON Products
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM OrderDetails od
        INNER JOIN deleted d ON od.ProductID = d.ProductID
    )
    BEGIN
        RAISERROR ('Cannot delete product(s) with existing orders.', 16, 1);
        ROLLBACK TRANSACTION;
    END
    ELSE
    BEGIN
        DELETE FROM Products
        WHERE ProductID IN (SELECT ProductID FROM deleted);
    END
END;
GO

--Create 3 sub-queries
--Get Orders with High Total Amounts
SELECT OrderID, OrderDate, TotalAmount, Status, CustomerID
FROM Orders
WHERE TotalAmount > (
    SELECT AVG(TotalAmount)
    FROM Orders
);

--Retrieve Customers with Most Orders
SELECT TOP 5
    c.CustomerID,
    c.FirstName,
    c.LastName,
    COUNT(o.OrderID) AS TotalOrders
FROM
    Customers c
JOIN
    Orders o ON c.CustomerID = o.CustomerID
GROUP BY
    c.CustomerID,
    c.FirstName,
    c.LastName
ORDER BY
    TotalOrders DESC;

--List of Products with Low Stock Quantity
SELECT ProductID, ProductName, StockQuantity
FROM Products
WHERE StockQuantity < (
    SELECT AVG(StockQuantity)
    FROM Products
);

--10 selected system stored procedures

EXEC sp_help 'Customers';
EXEC sp_who;
EXEC sp_helptext 'GetCustomerOrders';
EXEC sp_spaceused 'Orders';
EXEC sp_rename 'Customers.FirstName', 'First_Name', 'COLUMN';

EXEC sp_depends 'Orders';


DECLARE @sql NVARCHAR(MAX);
SET @sql = N'SELECT * FROM Customers WHERE LastName = @LastName';
EXEC sp_executesql @sql, N'@LastName VARCHAR(50)', @LastName = 'Doe';

EXEC sp_helpindex 'Orders';

EXEC sp_helpconstraint 'Orders';

EXEC sp_columns 'Customers';


-- Create roles
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'MusicShopAdmin')
    CREATE ROLE MusicShopAdmin;
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'MusicShopManager')
    CREATE ROLE MusicShopManager;
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'MusicShopSales')
    CREATE ROLE MusicShopSales;
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'MusicShopAccountant')
    CREATE ROLE MusicShopAccountant;
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'MusicShopInventory')
    CREATE ROLE MusicShopInventory;
GO

-- Grant permissions to roles
-- Admin Role
GRANT CONTROL ON DATABASE::MusicShop TO MusicShopAdmin;

-- Manager Role
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Customers TO MusicShopManager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Suppliers TO MusicShopManager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Products TO MusicShopManager;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Orders TO MusicShopManager;
GRANT EXECUTE ON dbo.GetCustomerOrders TO MusicShopManager;

-- Sales Role
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Customers TO MusicShopSales;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Products TO MusicShopSales;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Orders TO MusicShopSales;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.OrderDetails TO MusicShopSales;
GRANT EXECUTE ON dbo.GetCustomerOrders TO MusicShopSales;
GRANT EXECUTE ON dbo.UpdateProductStock TO MusicShopSales;

-- Accountant Role
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Orders TO MusicShopAccountant;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.OrderDetails TO MusicShopAccountant;
GRANT SELECT ON dbo.Customers TO MusicShopAccountant;
GRANT EXECUTE ON dbo.GetHighValueOrders TO MusicShopAccountant;

-- Inventory Role
GRANT SELECT, UPDATE ON dbo.Inventory TO MusicShopInventory;
GRANT EXECUTE ON dbo.UpdateProductStock TO MusicShopInventory;

-- Create logins with passwords
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'AdminUser')
    CREATE LOGIN AdminUser WITH PASSWORD = '11111';
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'ManagerUser')
    CREATE LOGIN ManagerUser WITH PASSWORD = '11112';
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'SalesUser')
    CREATE LOGIN SalesUser WITH PASSWORD = '11113';
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'AccountantUser')
    CREATE LOGIN AccountantUser WITH PASSWORD = '11114';
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'InventoryUser')
    CREATE LOGIN InventoryUser WITH PASSWORD = '11115';
GO

-- Create users for the logins
USE MusicShop;
GO
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'AdminUser')
    CREATE USER [AdminUser] FOR LOGIN [AdminUser];
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'ManagerUser')
    CREATE USER [ManagerUser] FOR LOGIN [ManagerUser];
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'SalesUser')
    CREATE USER [SalesUser] FOR LOGIN [SalesUser];
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'AccountantUser')
    CREATE USER [AccountantUser] FOR LOGIN [AccountantUser];
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'InventoryUser')
    CREATE USER [InventoryUser] FOR LOGIN [InventoryUser];
GO

-- Assign roles to users
ALTER ROLE MusicShopAdmin ADD MEMBER [AdminUser];
ALTER ROLE MusicShopManager ADD MEMBER [ManagerUser];
ALTER ROLE MusicShopSales ADD MEMBER [SalesUser];
ALTER ROLE MusicShopAccountant ADD MEMBER [AccountantUser];
ALTER ROLE MusicShopInventory ADD MEMBER [InventoryUser];
GO

-- Check role membership
EXEC sp_helpuser 'AdminUser';

EXEC sp_helpuser 'ManagerUser';

EXEC sp_helpuser 'SalesUser';

EXEC sp_helpuser 'AccountantUser';

EXEC sp_helpuser 'InventoryUser';


--Create queries using the commands

--DISTINCT
SELECT DISTINCT City 
FROM Customers;

--MIN
SELECT CategoryID, MIN(Price) AS MinPrice 
FROM Products 
GROUP BY CategoryID;

--MAX
SELECT City, MAX(Salary) AS MaxSalary 
FROM Employees 
GROUP BY City;

--AVG
SELECT AVG(TotalAmount) AS AverageCompletedOrderAmount 
FROM Orders 
WHERE Status = 'Completed';

--COUNT
SELECT CustomerID, COUNT(OrderID) AS OrderCount 
FROM Orders 
GROUP BY CustomerID;

--HAVING
SELECT CustomerID, COUNT(OrderID) AS OrderCount 
FROM Orders 
GROUP BY CustomerID 
HAVING COUNT(OrderID) > 1;

--SELECT TOP
SELECT TOP 3 ProductName, Price 
FROM Products 
ORDER BY Price DESC;

--EXISTS
SELECT CustomerID, First_Name, LastName 
FROM Customers c 
WHERE EXISTS (SELECT 1 FROM Orders o WHERE o.CustomerID = c.CustomerID);

--CASE
SELECT OrderID, TotalAmount,
    CASE 
        WHEN TotalAmount < 100 THEN 'Low'
        WHEN TotalAmount BETWEEN 100 AND 500 THEN 'Medium'
        ELSE 'High'
    END AS AmountLabel 
FROM Orders;
