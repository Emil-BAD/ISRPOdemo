-- ============================================
-- УЛУЧШЕННЫЙ SQL скрипт для импорта данных из Excel
-- С обработкой ошибок и проверками
-- ============================================

USE ShoeStoreDB;
GO

-- Включаем Ad Hoc Distributed Queries
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure 'Ad Hoc Distributed Queries', 1;
RECONFIGURE;
GO

-- ============================================
-- ВСПОМОГАТЕЛЬНЫЕ ПЕРЕМЕННЫЕ
-- ============================================
DECLARE @ExcelPath NVARCHAR(500) = 'C:\путь\к\файлу\'; -- ИЗМЕНИТЕ ПУТЬ!
DECLARE @ErrorCount INT = 0;
DECLARE @SuccessCount INT = 0;

-- ============================================
-- 1. ИМПОРТ ПУНКТОВ ВЫДАЧИ (Warehouses)
-- ============================================
BEGIN TRY
    PRINT 'Начало импорта пунктов выдачи...';
    
    INSERT INTO Warehouses (WarehouseName, Address)
    SELECT 
        [Название склада] AS WarehouseName,
        [Адрес] AS Address
    FROM OPENROWSET(
        'Microsoft.ACE.OLEDB.12.0',
        'Excel 12.0;Database=' + @ExcelPath + 'пункты_выдачи.xlsx;HDR=YES',
        'SELECT * FROM [Sheet1$]'
    )
    WHERE [Название склада] IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM Warehouses WHERE WarehouseName = [Название склада]);
    
    SET @SuccessCount = @@ROWCOUNT;
    PRINT 'Импортировано пунктов выдачи: ' + CAST(@SuccessCount AS NVARCHAR(10));
END TRY
BEGIN CATCH
    SET @ErrorCount = @ErrorCount + 1;
    PRINT 'ОШИБКА при импорте пунктов выдачи: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================
-- 2. ИМПОРТ ПОЛЬЗОВАТЕЛЕЙ (Users)
-- ============================================
BEGIN TRY
    PRINT 'Начало импорта пользователей...';
    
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
    
    INSERT INTO #TempUsers (Login, Password, FirstName, LastName, MiddleName, Email, Phone, RoleName)
    SELECT 
        [Логин] AS Login,
        [Пароль] AS Password,
        [Имя] AS FirstName,
        [Фамилия] AS LastName,
        [Отчество] AS MiddleName,
        [Email] AS Email,
        [Телефон] AS Phone,
        [Роль] AS RoleName
    FROM OPENROWSET(
        'Microsoft.ACE.OLEDB.12.0',
        'Excel 12.0;Database=' + @ExcelPath + 'user_import.xlsx;HDR=YES',
        'SELECT * FROM [Sheet1$]'
    );
    
    -- Проверяем наличие ролей
    IF EXISTS (SELECT 1 FROM #TempUsers t LEFT JOIN Roles r ON r.RoleName = t.RoleName WHERE r.RoleID IS NULL)
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены пользователи с несуществующими ролями!';
        SELECT DISTINCT RoleName FROM #TempUsers t 
        WHERE NOT EXISTS (SELECT 1 FROM Roles r WHERE r.RoleName = t.RoleName);
    END
    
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
    
    SET @SuccessCount = @@ROWCOUNT;
    PRINT 'Импортировано пользователей: ' + CAST(@SuccessCount AS NVARCHAR(10));
    
    DROP TABLE #TempUsers;
END TRY
BEGIN CATCH
    SET @ErrorCount = @ErrorCount + 1;
    PRINT 'ОШИБКА при импорте пользователей: ' + ERROR_MESSAGE();
    IF OBJECT_ID('tempdb..#TempUsers') IS NOT NULL DROP TABLE #TempUsers;
END CATCH
GO

-- ============================================
-- 3. ИМПОРТ ТОВАРОВ (Products)
-- ============================================
BEGIN TRY
    PRINT 'Начало импорта товаров...';
    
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
    
    INSERT INTO #TempProducts (SKU, Name, CategoryName, ManufacturerName, SupplierName, UnitName, Description, BasePrice, Gender)
    SELECT 
        [Артикул] AS SKU,
        [Название] AS Name,
        [Категория] AS CategoryName,
        [Производитель] AS ManufacturerName,
        [Поставщик] AS SupplierName,
        [Единица измерения] AS UnitName,
        [Описание] AS Description,
        CAST([Цена] AS DECIMAL(18,2)) AS BasePrice,
        [Гендер] AS Gender
    FROM OPENROWSET(
        'Microsoft.ACE.OLEDB.12.0',
        'Excel 12.0;Database=' + @ExcelPath + 'tovar.xlsx;HDR=YES',
        'SELECT * FROM [Sheet1$]'
    );
    
    -- Проверяем наличие категорий
    IF EXISTS (SELECT 1 FROM #TempProducts t LEFT JOIN Categories c ON c.CategoryName = t.CategoryName WHERE c.CategoryID IS NULL)
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены товары с несуществующими категориями!';
        SELECT DISTINCT CategoryName FROM #TempProducts t 
        WHERE NOT EXISTS (SELECT 1 FROM Categories c WHERE c.CategoryName = t.CategoryName);
    END
    
    -- Проверяем наличие единиц измерения
    IF EXISTS (SELECT 1 FROM #TempProducts t LEFT JOIN Units u ON u.UnitName = t.UnitName WHERE u.UnitID IS NULL)
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены товары с несуществующими единицами измерения!';
        SELECT DISTINCT UnitName FROM #TempProducts t 
        WHERE NOT EXISTS (SELECT 1 FROM Units u WHERE u.UnitName = t.UnitName);
    END
    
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
        CASE 
            WHEN t.Gender IN ('M', 'F', 'U') THEN t.Gender
            ELSE NULL
        END AS Gender,
        1 AS IsActive,
        GETDATE() AS CreatedAt
    FROM #TempProducts t
    INNER JOIN Categories c ON c.CategoryName = t.CategoryName
    INNER JOIN Units u ON u.UnitName = t.UnitName
    LEFT JOIN Manufacturers m ON m.Name = t.ManufacturerName
    LEFT JOIN Suppliers s ON s.Name = t.SupplierName
    WHERE t.SKU IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM Products WHERE SKU = t.SKU);
    
    SET @SuccessCount = @@ROWCOUNT;
    PRINT 'Импортировано товаров: ' + CAST(@SuccessCount AS NVARCHAR(10));
    
    DROP TABLE #TempProducts;
END TRY
BEGIN CATCH
    SET @ErrorCount = @ErrorCount + 1;
    PRINT 'ОШИБКА при импорте товаров: ' + ERROR_MESSAGE();
    IF OBJECT_ID('tempdb..#TempProducts') IS NOT NULL DROP TABLE #TempProducts;
END CATCH
GO

-- ============================================
-- 4. ИМПОРТ ЗАКАЗОВ (Orders и OrderItems)
-- ============================================
BEGIN TRY
    PRINT 'Начало импорта заказов...';
    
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
    
    INSERT INTO #TempOrders (OrderNumber, UserLogin, OrderDate, StatusName, Comment, ProductSKU, Quantity, UnitPrice, DiscountPercent)
    SELECT 
        [Номер заказа] AS OrderNumber,
        [Логин пользователя] AS UserLogin,
        CAST([Дата заказа] AS DATETIME2) AS OrderDate,
        [Статус] AS StatusName,
        [Комментарий] AS Comment,
        [Артикул товара] AS ProductSKU,
        CAST([Количество] AS INT) AS Quantity,
        CAST([Цена за единицу] AS DECIMAL(18,2)) AS UnitPrice,
        CAST([Скидка %] AS DECIMAL(5,2)) AS DiscountPercent
    FROM OPENROWSET(
        'Microsoft.ACE.OLEDB.12.0',
        'Excel 12.0;Database=' + @ExcelPath + 'заказ_import.xlsx;HDR=YES',
        'SELECT * FROM [Sheet1$]'
    );
    
    -- Проверяем наличие пользователей
    IF EXISTS (SELECT 1 FROM #TempOrders t LEFT JOIN Users u ON u.Login = t.UserLogin WHERE u.UserID IS NULL)
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены заказы с несуществующими пользователями!';
        SELECT DISTINCT UserLogin FROM #TempOrders t 
        WHERE NOT EXISTS (SELECT 1 FROM Users u WHERE u.Login = t.UserLogin);
    END
    
    -- Проверяем наличие статусов
    IF EXISTS (SELECT 1 FROM #TempOrders t LEFT JOIN OrderStatuses os ON os.StatusName = t.StatusName WHERE os.StatusID IS NULL)
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены заказы с несуществующими статусами!';
        SELECT DISTINCT StatusName FROM #TempOrders t 
        WHERE NOT EXISTS (SELECT 1 FROM OrderStatuses os WHERE os.StatusName = t.StatusName);
    END
    
    -- Вставляем заказы
    INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt)
    SELECT DISTINCT
        t.OrderNumber,
        u.UserID,
        t.OrderDate,
        os.StatusID,
        t.Comment,
        (SELECT SUM(Quantity * UnitPrice * (1 - ISNULL(DiscountPercent, 0) / 100.0))
         FROM #TempOrders t2
         WHERE t2.OrderNumber = t.OrderNumber) AS TotalAmount,
        t.OrderDate AS CreatedAt
    FROM #TempOrders t
    INNER JOIN Users u ON u.Login = t.UserLogin
    INNER JOIN OrderStatuses os ON os.StatusName = t.StatusName
    WHERE t.OrderNumber IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM Orders WHERE OrderNumber = t.OrderNumber);
    
    SET @SuccessCount = @@ROWCOUNT;
    PRINT 'Импортировано заказов: ' + CAST(@SuccessCount AS NVARCHAR(10));
    
    -- Вставляем позиции заказов
    INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent)
    SELECT 
        o.OrderID,
        p.ProductID,
        t.Quantity,
        t.UnitPrice,
        ISNULL(t.DiscountPercent, 0) AS DiscountPercent
    FROM #TempOrders t
    INNER JOIN Orders o ON o.OrderNumber = t.OrderNumber
    INNER JOIN Products p ON p.SKU = t.ProductSKU
    WHERE t.ProductSKU IS NOT NULL
      AND t.Quantity > 0;
    
    SET @SuccessCount = @@ROWCOUNT;
    PRINT 'Импортировано позиций заказов: ' + CAST(@SuccessCount AS NVARCHAR(10));
    
    DROP TABLE #TempOrders;
END TRY
BEGIN CATCH
    SET @ErrorCount = @ErrorCount + 1;
    PRINT 'ОШИБКА при импорте заказов: ' + ERROR_MESSAGE();
    IF OBJECT_ID('tempdb..#TempOrders') IS NOT NULL DROP TABLE #TempOrders;
END CATCH
GO

-- Отключаем Ad Hoc Distributed Queries
EXEC sp_configure 'Ad Hoc Distributed Queries', 0;
RECONFIGURE;
EXEC sp_configure 'show advanced options', 0;
RECONFIGURE;
GO

PRINT '========================================';
PRINT 'Импорт данных завершен!';
PRINT 'Количество ошибок: ' + CAST(@ErrorCount AS NVARCHAR(10));
PRINT '========================================';
GO



