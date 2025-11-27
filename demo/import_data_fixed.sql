-- ============================================
-- ИСПРАВЛЕННЫЙ SQL скрипт для импорта данных из Excel
-- С правильной обработкой путей с кириллицей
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
-- 1. ИМПОРТ ПУНКТОВ ВЫДАЧИ (Warehouses)
-- ============================================

BEGIN TRY
    PRINT '========================================';
    PRINT '1. Импорт пунктов выдачи (Warehouses)...';
    PRINT '========================================';
    
    -- Используем динамический SQL с правильным экранированием
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @FilePath NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Пункты выдачи_import.xlsx';
    
    -- Вариант 1: Sheet1$
    SET @SQL = N'
    INSERT INTO Warehouses (WarehouseName, Address)
    SELECT DISTINCT
        ISNULL([Название склада], '''') AS WarehouseName,
        ISNULL([Адрес], '''') AS Address
    FROM OPENROWSET(
        ''Microsoft.ACE.OLEDB.12.0'',
        ''Excel 12.0;Database=' + REPLACE(@FilePath, '''', '''''') + ';HDR=YES;IMEX=1'',
        ''SELECT * FROM [Sheet1$]''
    )
    WHERE [Название склада] IS NOT NULL 
      AND [Название склада] <> ''''
      AND NOT EXISTS (
          SELECT 1 FROM Warehouses 
          WHERE WarehouseName = [Название склада]
      );';
    
    EXEC sp_executesql @SQL;
    PRINT 'Импортировано пунктов выдачи: ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
END TRY
BEGIN CATCH
    PRINT 'ОШИБКА при импорте пунктов выдачи: ' + ERROR_MESSAGE();
    
    -- Пробуем Лист1$
    BEGIN TRY
        PRINT 'Попытка альтернативного варианта (Лист1$)...';
        DECLARE @SQLAlt NVARCHAR(MAX);
        DECLARE @FilePathAlt NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Пункты выдачи_import.xlsx';
        
        SET @SQLAlt = N'
        INSERT INTO Warehouses (WarehouseName, Address)
        SELECT DISTINCT
            ISNULL([Название склада], '''') AS WarehouseName,
            ISNULL([Адрес], '''') AS Address
        FROM OPENROWSET(
            ''Microsoft.ACE.OLEDB.12.0'',
            ''Excel 12.0;Database=' + REPLACE(@FilePathAlt, '''', '''''') + ';HDR=YES;IMEX=1'',
            ''SELECT * FROM [Лист1$]''
        )
        WHERE [Название склада] IS NOT NULL 
          AND [Название склада] <> ''''
          AND NOT EXISTS (
              SELECT 1 FROM Warehouses 
              WHERE WarehouseName = [Название склада]
          );';
        
        EXEC sp_executesql @SQLAlt;
        PRINT 'Импортировано пунктов выдачи (альтернативный вариант): ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    END TRY
    BEGIN CATCH
        PRINT 'Альтернативный вариант также не сработал: ' + ERROR_MESSAGE();
        PRINT '';
        PRINT 'ВОЗМОЖНЫЕ ПРИЧИНЫ:';
        PRINT '1. Файл не существует или путь неверный';
        PRINT '2. Файл открыт в Excel - закройте его';
        PRINT '3. Лист называется не Sheet1 или Лист1';
        PRINT '4. Не установлен Microsoft Access Database Engine';
        PRINT '5. SQL Server не имеет прав доступа к файлу';
    END CATCH
END CATCH
GO

-- ============================================
-- 2. ИМПОРТ ПОЛЬЗОВАТЕЛЕЙ (Users)
-- ============================================

BEGIN TRY
    PRINT '========================================';
    PRINT '2. Импорт пользователей (Users)...';
    PRINT '========================================';
    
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
    
    DECLARE @SQL2 NVARCHAR(MAX);
    DECLARE @FilePath2 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\user_import.xlsx';
    
    SET @SQL2 = N'
    INSERT INTO #TempUsers (Login, Password, FirstName, LastName, MiddleName, Email, Phone, RoleName)
    SELECT 
        ISNULL([Логин], '''') AS Login,
        ISNULL([Пароль], '''') AS Password,
        ISNULL([Имя], '''') AS FirstName,
        ISNULL([Фамилия], '''') AS LastName,
        ISNULL([Отчество], '''') AS MiddleName,
        ISNULL([Email], '''') AS Email,
        ISNULL([Телефон], '''') AS Phone,
        ISNULL([Роль], '''') AS RoleName
    FROM OPENROWSET(
        ''Microsoft.ACE.OLEDB.12.0'',
        ''Excel 12.0;Database=' + REPLACE(@FilePath2, '''', '''''') + ';HDR=YES;IMEX=1'',
        ''SELECT * FROM [Sheet1$]''
    )
    WHERE [Логин] IS NOT NULL AND [Логин] <> '''';';
    
    EXEC sp_executesql @SQL2;
    
    -- Проверка на несуществующие роли
    IF EXISTS (
        SELECT 1 FROM #TempUsers t 
        LEFT JOIN Roles r ON r.RoleName = t.RoleName 
        WHERE r.RoleID IS NULL AND t.RoleName <> ''
    )
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены пользователи с несуществующими ролями:';
        SELECT DISTINCT RoleName 
        FROM #TempUsers t 
        WHERE NOT EXISTS (SELECT 1 FROM Roles r WHERE r.RoleName = t.RoleName)
          AND RoleName <> '';
    END
    
    INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt)
    SELECT 
        t.Login,
        HASHBYTES('SHA2_256', t.Password) AS PasswordHash,
        t.FirstName,
        t.LastName,
        NULLIF(t.MiddleName, '') AS MiddleName,
        NULLIF(t.Email, '') AS Email,
        NULLIF(t.Phone, '') AS Phone,
        r.RoleID,
        1 AS IsActive,
        GETDATE() AS CreatedAt
    FROM #TempUsers t
    INNER JOIN Roles r ON r.RoleName = t.RoleName
    WHERE t.Login IS NOT NULL 
      AND t.Login <> ''
      AND t.FirstName IS NOT NULL 
      AND t.FirstName <> ''
      AND t.LastName IS NOT NULL 
      AND t.LastName <> ''
      AND NOT EXISTS (SELECT 1 FROM Users WHERE Login = t.Login);
    
    PRINT 'Импортировано пользователей: ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    
    DROP TABLE #TempUsers;
END TRY
BEGIN CATCH
    PRINT 'ОШИБКА при импорте пользователей: ' + ERROR_MESSAGE();
    
    BEGIN TRY
        PRINT 'Попытка альтернативного варианта (Лист1$)...';
        DECLARE @SQL2Alt NVARCHAR(MAX);
        DECLARE @FilePath2Alt NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\user_import.xlsx';
        
        SET @SQL2Alt = N'
        INSERT INTO #TempUsers (Login, Password, FirstName, LastName, MiddleName, Email, Phone, RoleName)
        SELECT 
            ISNULL([Логин], '''') AS Login,
            ISNULL([Пароль], '''') AS Password,
            ISNULL([Имя], '''') AS FirstName,
            ISNULL([Фамилия], '''') AS LastName,
            ISNULL([Отчество], '''') AS MiddleName,
            ISNULL([Email], '''') AS Email,
            ISNULL([Телефон], '''') AS Phone,
            ISNULL([Роль], '''') AS RoleName
        FROM OPENROWSET(
            ''Microsoft.ACE.OLEDB.12.0'',
            ''Excel 12.0;Database=' + REPLACE(@FilePath2Alt, '''', '''''') + ';HDR=YES;IMEX=1'',
            ''SELECT * FROM [Лист1$]''
        )
        WHERE [Логин] IS NOT NULL AND [Логин] <> '''';';
        
        EXEC sp_executesql @SQL2Alt;
        
        INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt)
        SELECT 
            t.Login,
            HASHBYTES('SHA2_256', t.Password) AS PasswordHash,
            t.FirstName,
            t.LastName,
            NULLIF(t.MiddleName, '') AS MiddleName,
            NULLIF(t.Email, '') AS Email,
            NULLIF(t.Phone, '') AS Phone,
            r.RoleID,
            1 AS IsActive,
            GETDATE() AS CreatedAt
        FROM #TempUsers t
        INNER JOIN Roles r ON r.RoleName = t.RoleName
        WHERE t.Login IS NOT NULL 
          AND t.Login <> ''
          AND t.FirstName IS NOT NULL 
          AND t.FirstName <> ''
          AND t.LastName IS NOT NULL 
          AND t.LastName <> ''
          AND NOT EXISTS (SELECT 1 FROM Users WHERE Login = t.Login);
        
        PRINT 'Импортировано пользователей (альтернативный вариант): ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    END TRY
    BEGIN CATCH
        PRINT 'Альтернативный вариант не сработал: ' + ERROR_MESSAGE();
    END CATCH
    
    IF OBJECT_ID('tempdb..#TempUsers') IS NOT NULL DROP TABLE #TempUsers;
END CATCH
GO

-- ============================================
-- 3. ИМПОРТ ТОВАРОВ (Products)
-- ============================================

BEGIN TRY
    PRINT '========================================';
    PRINT '3. Импорт товаров (Products)...';
    PRINT '========================================';
    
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
    
    DECLARE @SQL3 NVARCHAR(MAX);
    DECLARE @FilePath3 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Tovar.xlsx';
    
    SET @SQL3 = N'
    INSERT INTO #TempProducts (SKU, Name, CategoryName, ManufacturerName, SupplierName, UnitName, Description, BasePrice, Gender)
    SELECT 
        ISNULL([Артикул], '''') AS SKU,
        ISNULL([Название], '''') AS Name,
        ISNULL([Категория], '''') AS CategoryName,
        ISNULL([Производитель], '''') AS ManufacturerName,
        ISNULL([Поставщик], '''') AS SupplierName,
        ISNULL([Единица измерения], '''') AS UnitName,
        ISNULL([Описание], '''') AS Description,
        CAST(ISNULL([Цена], 0) AS DECIMAL(18,2)) AS BasePrice,
        CASE 
            WHEN UPPER(ISNULL([Гендер], '''')) = ''M'' THEN ''M''
            WHEN UPPER(ISNULL([Гендер], '''')) = ''F'' THEN ''F''
            WHEN UPPER(ISNULL([Гендер], '''')) = ''U'' THEN ''U''
            ELSE NULL
        END AS Gender
    FROM OPENROWSET(
        ''Microsoft.ACE.OLEDB.12.0'',
        ''Excel 12.0;Database=' + REPLACE(@FilePath3, '''', '''''') + ';HDR=YES;IMEX=1'',
        ''SELECT * FROM [Sheet1$]''
    )
    WHERE [Артикул] IS NOT NULL AND [Артикул] <> '''';';
    
    EXEC sp_executesql @SQL3;
    
    -- Проверки на несуществующие категории и единицы
    IF EXISTS (
        SELECT 1 FROM #TempProducts t 
        LEFT JOIN Categories c ON c.CategoryName = t.CategoryName 
        WHERE c.CategoryID IS NULL AND t.CategoryName <> ''
    )
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены товары с несуществующими категориями:';
        SELECT DISTINCT CategoryName 
        FROM #TempProducts t 
        WHERE NOT EXISTS (SELECT 1 FROM Categories c WHERE c.CategoryName = t.CategoryName)
          AND CategoryName <> '';
    END
    
    IF EXISTS (
        SELECT 1 FROM #TempProducts t 
        LEFT JOIN Units u ON u.UnitName = t.UnitName 
        WHERE u.UnitID IS NULL AND t.UnitName <> ''
    )
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены товары с несуществующими единицами измерения:';
        SELECT DISTINCT UnitName 
        FROM #TempProducts t 
        WHERE NOT EXISTS (SELECT 1 FROM Units u WHERE u.UnitName = t.UnitName)
          AND UnitName <> '';
    END
    
    INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt)
    SELECT 
        t.SKU,
        t.Name,
        c.CategoryID,
        NULLIF(m.ManufacturerID, 0) AS ManufacturerID,
        NULLIF(s.SupplierID, 0) AS SupplierID,
        u.UnitID,
        NULLIF(t.Description, '') AS Description,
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
      AND t.SKU <> ''
      AND t.Name IS NOT NULL 
      AND t.Name <> ''
      AND NOT EXISTS (SELECT 1 FROM Products WHERE SKU = t.SKU);
    
    PRINT 'Импортировано товаров: ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    
    DROP TABLE #TempProducts;
END TRY
BEGIN CATCH
    PRINT 'ОШИБКА при импорте товаров: ' + ERROR_MESSAGE();
    
    BEGIN TRY
        PRINT 'Попытка альтернативного варианта (Лист1$)...';
        DECLARE @SQL3Alt NVARCHAR(MAX);
        DECLARE @FilePath3Alt NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Tovar.xlsx';
        
        SET @SQL3Alt = N'
        INSERT INTO #TempProducts (SKU, Name, CategoryName, ManufacturerName, SupplierName, UnitName, Description, BasePrice, Gender)
        SELECT 
            ISNULL([Артикул], '''') AS SKU,
            ISNULL([Название], '''') AS Name,
            ISNULL([Категория], '''') AS CategoryName,
            ISNULL([Производитель], '''') AS ManufacturerName,
            ISNULL([Поставщик], '''') AS SupplierName,
            ISNULL([Единица измерения], '''') AS UnitName,
            ISNULL([Описание], '''') AS Description,
            CAST(ISNULL([Цена], 0) AS DECIMAL(18,2)) AS BasePrice,
            CASE 
                WHEN UPPER(ISNULL([Гендер], '''')) = ''M'' THEN ''M''
                WHEN UPPER(ISNULL([Гендер], '''')) = ''F'' THEN ''F''
                WHEN UPPER(ISNULL([Гендер], '''')) = ''U'' THEN ''U''
                ELSE NULL
            END AS Gender
        FROM OPENROWSET(
            ''Microsoft.ACE.OLEDB.12.0'',
            ''Excel 12.0;Database=' + REPLACE(@FilePath3Alt, '''', '''''') + ';HDR=YES;IMEX=1'',
            ''SELECT * FROM [Лист1$]''
        )
        WHERE [Артикул] IS NOT NULL AND [Артикул] <> '''';';
        
        EXEC sp_executesql @SQL3Alt;
        
        INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt)
        SELECT 
            t.SKU,
            t.Name,
            c.CategoryID,
            NULLIF(m.ManufacturerID, 0) AS ManufacturerID,
            NULLIF(s.SupplierID, 0) AS SupplierID,
            u.UnitID,
            NULLIF(t.Description, '') AS Description,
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
          AND t.SKU <> ''
          AND t.Name IS NOT NULL 
          AND t.Name <> ''
          AND NOT EXISTS (SELECT 1 FROM Products WHERE SKU = t.SKU);
        
        PRINT 'Импортировано товаров (альтернативный вариант): ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    END TRY
    BEGIN CATCH
        PRINT 'Альтернативный вариант не сработал: ' + ERROR_MESSAGE();
    END CATCH
    
    IF OBJECT_ID('tempdb..#TempProducts') IS NOT NULL DROP TABLE #TempProducts;
END CATCH
GO

-- ============================================
-- 4. ИМПОРТ ЗАКАЗОВ (Orders и OrderItems)
-- ============================================

BEGIN TRY
    PRINT '========================================';
    PRINT '4. Импорт заказов (Orders и OrderItems)...';
    PRINT '========================================';
    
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
    
    DECLARE @SQL4 NVARCHAR(MAX);
    DECLARE @FilePath4 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Заказ_import.xlsx';
    
    SET @SQL4 = N'
    INSERT INTO #TempOrders (OrderNumber, UserLogin, OrderDate, StatusName, Comment, ProductSKU, Quantity, UnitPrice, DiscountPercent)
    SELECT 
        ISNULL([Номер заказа], '''') AS OrderNumber,
        ISNULL([Логин пользователя], '''') AS UserLogin,
        CAST(ISNULL([Дата заказа], GETDATE()) AS DATETIME2) AS OrderDate,
        ISNULL([Статус], '''') AS StatusName,
        ISNULL([Комментарий], '''') AS Comment,
        ISNULL([Артикул товара], '''') AS ProductSKU,
        CAST(ISNULL([Количество], 0) AS INT) AS Quantity,
        CAST(ISNULL([Цена за единицу], 0) AS DECIMAL(18,2)) AS UnitPrice,
        CAST(ISNULL([Скидка %], 0) AS DECIMAL(5,2)) AS DiscountPercent
    FROM OPENROWSET(
        ''Microsoft.ACE.OLEDB.12.0'',
        ''Excel 12.0;Database=' + REPLACE(@FilePath4, '''', '''''') + ';HDR=YES;IMEX=1'',
        ''SELECT * FROM [Sheet1$]''
    )
    WHERE [Номер заказа] IS NOT NULL AND [Номер заказа] <> '''';';
    
    EXEC sp_executesql @SQL4;
    
    -- Проверки на несуществующих пользователей, статусы и товары
    IF EXISTS (
        SELECT 1 FROM #TempOrders t 
        LEFT JOIN Users u ON u.Login = t.UserLogin 
        WHERE u.UserID IS NULL AND t.UserLogin <> ''
    )
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены заказы с несуществующими пользователями:';
        SELECT DISTINCT UserLogin 
        FROM #TempOrders t 
        WHERE NOT EXISTS (SELECT 1 FROM Users u WHERE u.Login = t.UserLogin)
          AND UserLogin <> '';
    END
    
    IF EXISTS (
        SELECT 1 FROM #TempOrders t 
        LEFT JOIN OrderStatuses os ON os.StatusName = t.StatusName 
        WHERE os.StatusID IS NULL AND t.StatusName <> ''
    )
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены заказы с несуществующими статусами:';
        SELECT DISTINCT StatusName 
        FROM #TempOrders t 
        WHERE NOT EXISTS (SELECT 1 FROM OrderStatuses os WHERE os.StatusName = t.StatusName)
          AND StatusName <> '';
    END
    
    IF EXISTS (
        SELECT 1 FROM #TempOrders t 
        LEFT JOIN Products p ON p.SKU = t.ProductSKU 
        WHERE p.ProductID IS NULL AND t.ProductSKU <> ''
    )
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены позиции заказов с несуществующими товарами:';
        SELECT DISTINCT ProductSKU 
        FROM #TempOrders t 
        WHERE NOT EXISTS (SELECT 1 FROM Products p WHERE p.SKU = t.ProductSKU)
          AND ProductSKU <> '';
    END
    
    -- Вставляем заказы
    INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt)
    SELECT DISTINCT
        t.OrderNumber,
        u.UserID,
        t.OrderDate,
        os.StatusID,
        NULLIF(t.Comment, '') AS Comment,
        ISNULL((
            SELECT SUM(Quantity * UnitPrice * (1 - ISNULL(DiscountPercent, 0) / 100.0))
            FROM #TempOrders t2
            WHERE t2.OrderNumber = t.OrderNumber
              AND EXISTS (SELECT 1 FROM Products p WHERE p.SKU = t2.ProductSKU)
        ), 0) AS TotalAmount,
        t.OrderDate AS CreatedAt
    FROM #TempOrders t
    INNER JOIN Users u ON u.Login = t.UserLogin
    INNER JOIN OrderStatuses os ON os.StatusName = t.StatusName
    WHERE t.OrderNumber IS NOT NULL 
      AND t.OrderNumber <> ''
      AND NOT EXISTS (SELECT 1 FROM Orders WHERE OrderNumber = t.OrderNumber);
    
    PRINT 'Импортировано заказов: ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    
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
      AND t.ProductSKU <> ''
      AND t.Quantity > 0;
    
    PRINT 'Импортировано позиций заказов: ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    
    DROP TABLE #TempOrders;
END TRY
BEGIN CATCH
    PRINT 'ОШИБКА при импорте заказов: ' + ERROR_MESSAGE();
    
    BEGIN TRY
        PRINT 'Попытка альтернативного варианта (Лист1$)...';
        DECLARE @SQL4Alt NVARCHAR(MAX);
        DECLARE @FilePath4Alt NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Заказ_import.xlsx';
        
        SET @SQL4Alt = N'
        INSERT INTO #TempOrders (OrderNumber, UserLogin, OrderDate, StatusName, Comment, ProductSKU, Quantity, UnitPrice, DiscountPercent)
        SELECT 
            ISNULL([Номер заказа], '''') AS OrderNumber,
            ISNULL([Логин пользователя], '''') AS UserLogin,
            CAST(ISNULL([Дата заказа], GETDATE()) AS DATETIME2) AS OrderDate,
            ISNULL([Статус], '''') AS StatusName,
            ISNULL([Комментарий], '''') AS Comment,
            ISNULL([Артикул товара], '''') AS ProductSKU,
            CAST(ISNULL([Количество], 0) AS INT) AS Quantity,
            CAST(ISNULL([Цена за единицу], 0) AS DECIMAL(18,2)) AS UnitPrice,
            CAST(ISNULL([Скидка %], 0) AS DECIMAL(5,2)) AS DiscountPercent
        FROM OPENROWSET(
            ''Microsoft.ACE.OLEDB.12.0'',
            ''Excel 12.0;Database=' + REPLACE(@FilePath4Alt, '''', '''''') + ';HDR=YES;IMEX=1'',
            ''SELECT * FROM [Лист1$]''
        )
        WHERE [Номер заказа] IS NOT NULL AND [Номер заказа] <> '''';';
        
        EXEC sp_executesql @SQL4Alt;
        
        INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt)
        SELECT DISTINCT
            t.OrderNumber,
            u.UserID,
            t.OrderDate,
            os.StatusID,
            NULLIF(t.Comment, '') AS Comment,
            ISNULL((
                SELECT SUM(Quantity * UnitPrice * (1 - ISNULL(DiscountPercent, 0) / 100.0))
                FROM #TempOrders t2
                WHERE t2.OrderNumber = t.OrderNumber
                  AND EXISTS (SELECT 1 FROM Products p WHERE p.SKU = t2.ProductSKU)
            ), 0) AS TotalAmount,
            t.OrderDate AS CreatedAt
        FROM #TempOrders t
        INNER JOIN Users u ON u.Login = t.UserLogin
        INNER JOIN OrderStatuses os ON os.StatusName = t.StatusName
        WHERE t.OrderNumber IS NOT NULL 
          AND t.OrderNumber <> ''
          AND NOT EXISTS (SELECT 1 FROM Orders WHERE OrderNumber = t.OrderNumber);
        
        PRINT 'Импортировано заказов (альтернативный вариант): ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
        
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
          AND t.ProductSKU <> ''
          AND t.Quantity > 0;
        
        PRINT 'Импортировано позиций заказов (альтернативный вариант): ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    END TRY
    BEGIN CATCH
        PRINT 'Альтернативный вариант не сработал: ' + ERROR_MESSAGE();
    END CATCH
    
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
PRINT 'ИМПОРТ ДАННЫХ ЗАВЕРШЕН!';
PRINT '========================================';
GO

