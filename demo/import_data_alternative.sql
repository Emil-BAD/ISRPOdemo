-- ============================================
-- АЛЬТЕРНАТИВНЫЙ SQL скрипт для импорта данных
-- Использует BULK INSERT (требует CSV файлы)
-- ============================================

USE ShoeStoreDB;
GO

-- ============================================
-- ШАГ 1: Конвертируйте Excel в CSV
-- Используйте Excel: Файл -> Сохранить как -> CSV (разделители - запятые)
-- ============================================

-- ============================================
-- 1. ИМПОРТ ПУНКТОВ ВЫДАЧИ (Warehouses)
-- ============================================
-- CSV формат: WarehouseName,Address

IF OBJECT_ID('tempdb..#TempWarehouses') IS NOT NULL DROP TABLE #TempWarehouses;

CREATE TABLE #TempWarehouses (
    WarehouseName NVARCHAR(200),
    Address NVARCHAR(500)
);

BULK INSERT #TempWarehouses
FROM 'C:\путь\к\файлу\пункты_выдачи.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001' -- UTF-8
);

INSERT INTO Warehouses (WarehouseName, Address)
SELECT WarehouseName, Address
FROM #TempWarehouses
WHERE WarehouseName IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM Warehouses WHERE WarehouseName = #TempWarehouses.WarehouseName);

DROP TABLE #TempWarehouses;
GO

-- ============================================
-- 2. ИМПОРТ ПОЛЬЗОВАТЕЛЕЙ (Users)
-- ============================================
-- CSV формат: Login,Password,FirstName,LastName,MiddleName,Email,Phone,RoleName

IF OBJECT_ID('tempdb..#TempUsers') IS NOT NULL DROP TABLE #TempUsers;

CREATE TABLE #TempUsers (
    Login NVARCHAR(100),
    Password NVARCHAR(100),
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    MiddleName NVARCHAR(100),
    Email NVARCHAR(200),
    Phone NVARCHAR(50),
    RoleName NVARCHAR(50)
);

BULK INSERT #TempUsers
FROM 'C:\путь\к\файлу\user_import.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt)
SELECT 
    t.Login,
    HASHBYTES('SHA2_256', t.Password) AS PasswordHash,
    t.FirstName,
    t.LastName,
    t.MiddleName,
    t.Email,
    t.Phone,
    r.RoleID,
    1 AS IsActive,
    GETDATE() AS CreatedAt
FROM #TempUsers t
INNER JOIN Roles r ON r.RoleName = t.RoleName
WHERE t.Login IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM Users WHERE Login = t.Login);

DROP TABLE #TempUsers;
GO

-- ============================================
-- 3. ИМПОРТ ТОВАРОВ (Products)
-- ============================================
-- CSV формат: SKU,Name,CategoryName,ManufacturerName,SupplierName,UnitName,Description,BasePrice,Gender

IF OBJECT_ID('tempdb..#TempProducts') IS NOT NULL DROP TABLE #TempProducts;

CREATE TABLE #TempProducts (
    SKU NVARCHAR(100),
    Name NVARCHAR(300),
    CategoryName NVARCHAR(150),
    ManufacturerName NVARCHAR(200),
    SupplierName NVARCHAR(200),
    UnitName NVARCHAR(50),
    Description NVARCHAR(MAX),
    BasePrice DECIMAL(18,2),
    Gender CHAR(1)
);

BULK INSERT #TempProducts
FROM 'C:\путь\к\файлу\tovar.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt)
SELECT 
    t.SKU,
    t.Name,
    c.CategoryID,
    m.ManufacturerID,
    s.SupplierID,
    u.UnitID,
    t.Description,
    t.BasePrice,
    t.Gender,
    1 AS IsActive,
    GETDATE() AS CreatedAt
FROM #TempProducts t
INNER JOIN Categories c ON c.CategoryName = t.CategoryName
INNER JOIN Units u ON u.UnitName = t.UnitName
LEFT JOIN Manufacturers m ON m.Name = t.ManufacturerName
LEFT JOIN Suppliers s ON s.Name = t.SupplierName
WHERE t.SKU IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM Products WHERE SKU = t.SKU);

DROP TABLE #TempProducts;
GO

-- ============================================
-- 4. ИМПОРТ ЗАКАЗОВ (Orders и OrderItems)
-- ============================================
-- CSV формат: OrderNumber,UserLogin,OrderDate,StatusName,Comment,ProductSKU,Quantity,UnitPrice,DiscountPercent

IF OBJECT_ID('tempdb..#TempOrders') IS NOT NULL DROP TABLE #TempOrders;

CREATE TABLE #TempOrders (
    OrderNumber NVARCHAR(50),
    UserLogin NVARCHAR(100),
    OrderDate DATETIME2,
    StatusName NVARCHAR(50),
    Comment NVARCHAR(1000),
    ProductSKU NVARCHAR(100),
    Quantity INT,
    UnitPrice DECIMAL(18,2),
    DiscountPercent DECIMAL(5,2)
);

BULK INSERT #TempOrders
FROM 'C:\путь\к\файлу\заказ_import.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001'
);

-- Вставляем заказы
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt)
SELECT DISTINCT
    t.OrderNumber,
    u.UserID,
    t.OrderDate,
    os.StatusID,
    t.Comment,
    (SELECT SUM(Quantity * UnitPrice * (1 - DiscountPercent / 100.0))
     FROM #TempOrders t2
     WHERE t2.OrderNumber = t.OrderNumber) AS TotalAmount,
    t.OrderDate AS CreatedAt
FROM #TempOrders t
INNER JOIN Users u ON u.Login = t.UserLogin
INNER JOIN OrderStatuses os ON os.StatusName = t.StatusName
WHERE t.OrderNumber IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM Orders WHERE OrderNumber = t.OrderNumber);

-- Вставляем позиции заказов
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent)
SELECT 
    o.OrderID,
    p.ProductID,
    t.Quantity,
    t.UnitPrice,
    t.DiscountPercent
FROM #TempOrders t
INNER JOIN Orders o ON o.OrderNumber = t.OrderNumber
INNER JOIN Products p ON p.SKU = t.ProductSKU
WHERE t.ProductSKU IS NOT NULL
  AND t.Quantity > 0;

DROP TABLE #TempOrders;
GO

PRINT 'Импорт данных завершен успешно!';
GO



