-- ============================================
-- Генератор INSERT VALUES из Excel файлов
-- Этот скрипт читает данные из Excel и генерирует готовые INSERT VALUES запросы
-- ============================================

USE ShoeStoreDB;
GO

-- Включаем Ad Hoc Distributed Queries
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure 'Ad Hoc Distributed Queries', 1;
RECONFIGURE;
GO

PRINT '========================================';
PRINT 'ГЕНЕРАЦИЯ INSERT VALUES ЗАПРОСОВ';
PRINT '========================================';
PRINT '';
GO

-- ============================================
-- 1. ГЕНЕРАЦИЯ INSERT VALUES ДЛЯ ПУНКТОВ ВЫДАЧИ
-- ============================================

PRINT '-- ============================================';
PRINT '-- INSERT VALUES ДЛЯ ПУНКТОВ ВЫДАЧИ (Warehouses)';
PRINT '-- ============================================';
PRINT '';

DECLARE @SQL1 NVARCHAR(MAX);
DECLARE @FilePath1 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Пункты выдачи_import.xlsx';

SET @SQL1 = N'
SELECT 
    ''INSERT INTO Warehouses (WarehouseName, Address) VALUES ('''''' + 
    REPLACE(ISNULL([Адрес пункта выдачи], ''''), '''''', '''''''''') + 
    '''''', ''''''' + 
    REPLACE(ISNULL([Адрес пункта выдачи], ''''), '''''', '''''''''') + 
    ''''');''
FROM OPENROWSET(
    ''Microsoft.ACE.OLEDB.12.0'',
    ''Excel 12.0;Database=' + REPLACE(@FilePath1, '''', '''''') + ';HDR=YES;IMEX=1'',
    ''SELECT * FROM [Лист1$]''
)
WHERE [Адрес пункта выдачи] IS NOT NULL AND [Адрес пункта выдачи] <> '''';';

EXEC sp_executesql @SQL1;
PRINT '';
GO

-- ============================================
-- 2. ГЕНЕРАЦИЯ INSERT VALUES ДЛЯ ПОЛЬЗОВАТЕЛЕЙ
-- ============================================

PRINT '-- ============================================';
PRINT '-- INSERT VALUES ДЛЯ ПОЛЬЗОВАТЕЛЕЙ (Users)';
PRINT '-- ============================================';
PRINT '';

IF OBJECT_ID('tempdb..#TempUsersGen') IS NOT NULL DROP TABLE #TempUsersGen;

CREATE TABLE #TempUsersGen (
    Login NVARCHAR(100),
    Password NVARCHAR(100),
    FullName NVARCHAR(300),
    RoleName NVARCHAR(50),
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    MiddleName NVARCHAR(100)
);

DECLARE @SQL2 NVARCHAR(MAX);
DECLARE @FilePath2 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\user_import.xlsx';

SET @SQL2 = N'
INSERT INTO #TempUsersGen (Login, Password, FullName, RoleName)
SELECT 
    ISNULL([Логин], '''') AS Login,
    ISNULL([Пароль], '''') AS Password,
    ISNULL([ФИО], '''') AS FullName,
    ISNULL([Роль сотрудника], '''') AS RoleName
FROM OPENROWSET(
    ''Microsoft.ACE.OLEDB.12.0'',
    ''Excel 12.0;Database=' + REPLACE(@FilePath2, '''', '''''') + ';HDR=YES;IMEX=1'',
    ''SELECT * FROM [Лист1$]''
)
WHERE [Логин] IS NOT NULL AND [Логин] <> '''';';

EXEC sp_executesql @SQL2;

-- Парсим ФИО
UPDATE #TempUsersGen
SET 
    FirstName = CASE 
        WHEN CHARINDEX(' ', LTRIM(RTRIM(FullName))) > 0 
        THEN LTRIM(RTRIM(LEFT(FullName, CHARINDEX(' ', LTRIM(RTRIM(FullName))) - 1)))
        ELSE LTRIM(RTRIM(FullName))
    END,
    LastName = CASE 
        WHEN LEN(LTRIM(RTRIM(FullName))) - LEN(REPLACE(LTRIM(RTRIM(FullName)), ' ', '')) >= 2
        THEN LTRIM(RTRIM(SUBSTRING(FullName, 
            CHARINDEX(' ', LTRIM(RTRIM(FullName))) + 1, 
            CHARINDEX(' ', LTRIM(RTRIM(FullName)), CHARINDEX(' ', LTRIM(RTRIM(FullName))) + 1) - CHARINDEX(' ', LTRIM(RTRIM(FullName))) - 1)))
        WHEN CHARINDEX(' ', LTRIM(RTRIM(FullName))) > 0
        THEN LTRIM(RTRIM(SUBSTRING(FullName, CHARINDEX(' ', LTRIM(RTRIM(FullName))) + 1, LEN(FullName))))
        ELSE ''
    END,
    MiddleName = CASE 
        WHEN LEN(LTRIM(RTRIM(FullName))) - LEN(REPLACE(LTRIM(RTRIM(FullName)), ' ', '')) >= 2
        THEN LTRIM(RTRIM(SUBSTRING(FullName, 
            CHARINDEX(' ', LTRIM(RTRIM(FullName)), CHARINDEX(' ', LTRIM(RTRIM(FullName))) + 1) + 1, 
            LEN(FullName))))
        ELSE NULL
    END
WHERE FullName IS NOT NULL AND FullName <> '';

-- Получаем RoleID
SELECT 
    'INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) VALUES (' +
    '''' + REPLACE(Login, '''', '''''') + ''', ' +
    'CONVERT(VARBINARY(256), HASHBYTES(''SHA2_256'', ''' + REPLACE(Password, '''', '''''') + ''')), ' +
    '''' + REPLACE(FirstName, '''', '''''') + ''', ' +
    '''' + REPLACE(LastName, '''', '''''') + ''', ' +
    CASE WHEN MiddleName IS NULL OR MiddleName = '' THEN 'NULL' ELSE '''' + REPLACE(MiddleName, '''', '''''') + '''' END + ', ' +
    'NULL, ' + -- Email
    'NULL, ' + -- Phone
    '(SELECT RoleID FROM Roles WHERE RoleName = ''' + REPLACE(RoleName, '''', '''''') + '''), ' +
    '1, ' +
    'GETDATE());'
FROM #TempUsersGen
WHERE Login IS NOT NULL AND Login <> ''
  AND FirstName IS NOT NULL AND FirstName <> ''
  AND LastName IS NOT NULL AND LastName <> '';

DROP TABLE #TempUsersGen;
PRINT '';
GO

-- ============================================
-- 3. ГЕНЕРАЦИЯ INSERT VALUES ДЛЯ ТОВАРОВ
-- ============================================

PRINT '-- ============================================';
PRINT '-- INSERT VALUES ДЛЯ ТОВАРОВ (Products)';
PRINT '-- ============================================';
PRINT '';

IF OBJECT_ID('tempdb..#TempProductsGen') IS NOT NULL DROP TABLE #TempProductsGen;

CREATE TABLE #TempProductsGen (
    SKU NVARCHAR(100),
    Name NVARCHAR(300),
    CategoryName NVARCHAR(150),
    ManufacturerName NVARCHAR(200),
    SupplierName NVARCHAR(200),
    UnitName NVARCHAR(50),
    Description NVARCHAR(MAX),
    BasePrice DECIMAL(18,2)
);

DECLARE @SQL3 NVARCHAR(MAX);
DECLARE @FilePath3 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Tovar.xlsx';

SET @SQL3 = N'
INSERT INTO #TempProductsGen (SKU, Name, CategoryName, ManufacturerName, SupplierName, UnitName, Description, BasePrice)
SELECT 
    ISNULL([Артикул], '''') AS SKU,
    ISNULL([Наименование товара], '''') AS Name,
    ISNULL([Категория товара], '''') AS CategoryName,
    ISNULL([Производитель], '''') AS ManufacturerName,
    ISNULL([Поставщик], '''') AS SupplierName,
    ISNULL([Единица измерения], '''') AS UnitName,
    ISNULL([Описание товара], '''') AS Description,
    CAST(ISNULL([Цена], 0) AS DECIMAL(18,2)) AS BasePrice
FROM OPENROWSET(
    ''Microsoft.ACE.OLEDB.12.0'',
    ''Excel 12.0;Database=' + REPLACE(@FilePath3, '''', '''''') + ';HDR=YES;IMEX=1'',
    ''SELECT * FROM [Лист1$]''
)
WHERE [Артикул] IS NOT NULL AND [Артикул] <> '''';';

EXEC sp_executesql @SQL3;

SELECT 
    'INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) VALUES (' +
    '''' + REPLACE(SKU, '''', '''''') + ''', ' +
    '''' + REPLACE(Name, '''', '''''') + ''', ' +
    '(SELECT CategoryID FROM Categories WHERE CategoryName = ''' + REPLACE(CategoryName, '''', '''''') + '''), ' +
    CASE 
        WHEN ManufacturerName IS NULL OR ManufacturerName = '' 
        THEN 'NULL' 
        ELSE '(SELECT ManufacturerID FROM Manufacturers WHERE Name = ''' + REPLACE(ManufacturerName, '''', '''''') + ''')' 
    END + ', ' +
    CASE 
        WHEN SupplierName IS NULL OR SupplierName = '' 
        THEN 'NULL' 
        ELSE '(SELECT SupplierID FROM Suppliers WHERE Name = ''' + REPLACE(SupplierName, '''', '''''') + ''')' 
    END + ', ' +
    '(SELECT UnitID FROM Units WHERE UnitName = ''' + REPLACE(UnitName, '''', '''''') + '''), ' +
    CASE 
        WHEN Description IS NULL OR Description = '' 
        THEN 'NULL' 
        ELSE '''' + REPLACE(Description, '''', '''''') + '''' 
    END + ', ' +
    CAST(BasePrice AS NVARCHAR(50)) + ', ' +
    'NULL, ' + -- Gender
    '1, ' +
    'GETDATE());'
FROM #TempProductsGen
WHERE SKU IS NOT NULL AND SKU <> ''
  AND Name IS NOT NULL AND Name <> '';

DROP TABLE #TempProductsGen;
PRINT '';
GO

-- ============================================
-- 4. ГЕНЕРАЦИЯ INSERT VALUES ДЛЯ ЗАКАЗОВ
-- ============================================

PRINT '-- ============================================';
PRINT '-- INSERT VALUES ДЛЯ ЗАКАЗОВ (Orders)';
PRINT '-- ============================================';
PRINT '';

IF OBJECT_ID('tempdb..#TempOrdersGen') IS NOT NULL DROP TABLE #TempOrdersGen;

CREATE TABLE #TempOrdersGen (
    OrderNumber NVARCHAR(50),
    UserFullName NVARCHAR(300),
    OrderDate DATETIME2,
    StatusName NVARCHAR(50),
    Comment NVARCHAR(1000),
    ProductSKU NVARCHAR(100)
);

DECLARE @SQL4 NVARCHAR(MAX);
DECLARE @FilePath4 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Заказ_import.xlsx';

SET @SQL4 = N'
INSERT INTO #TempOrdersGen (OrderNumber, UserFullName, OrderDate, StatusName, Comment, ProductSKU)
SELECT 
    ISNULL([Номер заказа], '''') AS OrderNumber,
    ISNULL([ФИО авторизированного клиента], '''') AS UserFullName,
    CAST(ISNULL([Дата заказа], GETDATE()) AS DATETIME2) AS OrderDate,
    ISNULL([Статус заказа], '''') AS StatusName,
    ISNULL([Адрес пункта выдачи], '''') AS Comment,
    ISNULL([Артикул заказа], '''') AS ProductSKU
FROM OPENROWSET(
    ''Microsoft.ACE.OLEDB.12.0'',
    ''Excel 12.0;Database=' + REPLACE(@FilePath4, '''', '''''') + ';HDR=YES;IMEX=1'',
    ''SELECT * FROM [Лист1$]''
)
WHERE [Номер заказа] IS NOT NULL AND [Номер заказа] <> '''';';

EXEC sp_executesql @SQL4;

-- Генерируем INSERT для Orders
SELECT DISTINCT
    'INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) VALUES (' +
    '''' + REPLACE(OrderNumber, '''', '''''') + ''', ' +
    '(SELECT UserID FROM Users WHERE LTRIM(RTRIM(FirstName + '' '' + LastName + ISNULL('' '' + MiddleName, ''''''))) = ''' + REPLACE(LTRIM(RTRIM(UserFullName)), '''', '''''') + ''' OR LTRIM(RTRIM(FirstName + '' '' + LastName)) = ''' + REPLACE(LTRIM(RTRIM(UserFullName)), '''', '''''') + '''), ' +
    '''' + CONVERT(NVARCHAR(23), OrderDate, 121) + ''', ' +
    '(SELECT StatusID FROM OrderStatuses WHERE StatusName = ''' + REPLACE(StatusName, '''', '''''') + '''), ' +
    CASE 
        WHEN Comment IS NULL OR Comment = '' 
        THEN 'NULL' 
        ELSE '''' + REPLACE(Comment, '''', '''''') + '''' 
    END + ', ' +
    '(SELECT ISNULL(SUM(p.BasePrice), 0) FROM #TempOrdersGen t2 INNER JOIN Products p ON p.SKU = t2.ProductSKU WHERE t2.OrderNumber = ''' + REPLACE(OrderNumber, '''', '''''') + '''), ' +
    '''' + CONVERT(NVARCHAR(23), OrderDate, 121) + ''');'
FROM #TempOrdersGen
WHERE OrderNumber IS NOT NULL AND OrderNumber <> '';

PRINT '';
PRINT '-- ============================================';
PRINT '-- INSERT VALUES ДЛЯ ПОЗИЦИЙ ЗАКАЗОВ (OrderItems)';
PRINT '-- ============================================';
PRINT '';

-- Генерируем INSERT для OrderItems
SELECT 
    'INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) VALUES (' +
    '(SELECT OrderID FROM Orders WHERE OrderNumber = ''' + REPLACE(OrderNumber, '''', '''''') + '''), ' +
    '(SELECT ProductID FROM Products WHERE SKU = ''' + REPLACE(ProductSKU, '''', '''''') + '''), ' +
    '1, ' + -- Quantity
    '(SELECT BasePrice FROM Products WHERE SKU = ''' + REPLACE(ProductSKU, '''', '''''') + '''), ' +
    '0);' -- DiscountPercent
FROM #TempOrdersGen
WHERE OrderNumber IS NOT NULL AND OrderNumber <> ''
  AND ProductSKU IS NOT NULL AND ProductSKU <> '';

DROP TABLE #TempOrdersGen;
PRINT '';
GO

-- Отключаем Ad Hoc Distributed Queries
EXEC sp_configure 'Ad Hoc Distributed Queries', 0;
RECONFIGURE;
EXEC sp_configure 'show advanced options', 0;
RECONFIGURE;
GO

PRINT '========================================';
PRINT 'ГЕНЕРАЦИЯ ЗАВЕРШЕНА!';
PRINT 'Скопируйте сгенерированные INSERT запросы и выполните их.';
PRINT '========================================';
GO

