-- ============================================
-- SQL скрипт для импорта данных из Excel в MS SQL Server
-- База данных: ShoeStoreDB
-- Обновлено: использует Лист1$ и правильные названия столбцов
-- ============================================

USE ShoeStoreDB;
GO

-- Включаем Ad Hoc Distributed Queries для работы с OPENROWSET
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure 'Ad Hoc Distributed Queries', 1;
RECONFIGURE;
GO

-- ============================================
-- 1. ИМПОРТ ПУНКТОВ ВЫДАЧИ (Warehouses)
-- ============================================
-- Структура Excel: Адрес пункта выдачи

BEGIN TRY
    PRINT '========================================';
    PRINT '1. Импорт пунктов выдачи (Warehouses)...';
    PRINT '========================================';
    
    DECLARE @SQL1 NVARCHAR(MAX);
    DECLARE @FilePath1 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\Пункты выдачи_import.xlsx';
    
    SET @SQL1 = N'
    INSERT INTO Warehouses (WarehouseName, Address)
    SELECT DISTINCT
        ISNULL([Адрес пункта выдачи], '''') AS WarehouseName,
        ISNULL([Адрес пункта выдачи], '''') AS Address
    FROM OPENROWSET(
        ''Microsoft.ACE.OLEDB.12.0'',
        ''Excel 12.0;Database=' + REPLACE(@FilePath1, '''', '''''') + ';HDR=YES;IMEX=1'',
        ''SELECT * FROM [Лист1$]''
    )
    WHERE [Адрес пункта выдачи] IS NOT NULL 
      AND [Адрес пункта выдачи] <> ''''
      AND NOT EXISTS (
          SELECT 1 FROM Warehouses 
          WHERE WarehouseName = [Адрес пункта выдачи]
      );';
    
    EXEC sp_executesql @SQL1;
    
    PRINT 'Импортировано пунктов выдачи: ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
END TRY
BEGIN CATCH
    PRINT 'ОШИБКА при импорте пунктов выдачи: ' + ERROR_MESSAGE();
    PRINT 'Проверьте путь к файлу и наличие Microsoft Access Database Engine';
END CATCH
GO

-- ============================================
-- 2. ИМПОРТ ПОЛЬЗОВАТЕЛЕЙ (Users)
-- ============================================
-- Структура Excel: Роль сотрудника, ФИО, Логин, Пароль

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
        RoleName NVARCHAR(50),
        FullName NVARCHAR(300)
    );
    
    DECLARE @SQL2 NVARCHAR(MAX);
    DECLARE @FilePath2 NVARCHAR(500) = N'C:\Users\hat-p\OneDrive\Рабочий стол\demo\user_import.xlsx';
    
    SET @SQL2 = N'
    INSERT INTO #TempUsers (Login, Password, RoleName, FullName)
    SELECT 
        ISNULL([Логин], '''') AS Login,
        ISNULL([Пароль], '''') AS Password,
        ISNULL([Роль сотрудника], '''') AS RoleName,
        ISNULL([ФИО], '''') AS FullName
    FROM OPENROWSET(
        ''Microsoft.ACE.OLEDB.12.0'',
        ''Excel 12.0;Database=' + REPLACE(@FilePath2, '''', '''''') + ';HDR=YES;IMEX=1'',
        ''SELECT * FROM [Лист1$]''
    )
    WHERE [Логин] IS NOT NULL AND [Логин] <> '''';';
    
    EXEC sp_executesql @SQL2;
    
    -- Парсим ФИО на Имя, Фамилию, Отчество
    UPDATE #TempUsers
    SET 
        FirstName = CASE 
            WHEN CHARINDEX('' '', LTRIM(RTRIM(FullName))) > 0 
            THEN LTRIM(RTRIM(LEFT(FullName, CHARINDEX('' '', LTRIM(RTRIM(FullName))) - 1)))
            ELSE LTRIM(RTRIM(FullName))
        END,
        LastName = CASE 
            WHEN LEN(LTRIM(RTRIM(FullName))) - LEN(REPLACE(LTRIM(RTRIM(FullName)), '' '', '''')) >= 2
            THEN LTRIM(RTRIM(SUBSTRING(FullName, 
                CHARINDEX('' '', LTRIM(RTRIM(FullName))) + 1, 
                CHARINDEX('' '', LTRIM(RTRIM(FullName)), CHARINDEX('' '', LTRIM(RTRIM(FullName))) + 1) - CHARINDEX('' '', LTRIM(RTRIM(FullName))) - 1)))
            WHEN CHARINDEX('' '', LTRIM(RTRIM(FullName))) > 0
            THEN LTRIM(RTRIM(SUBSTRING(FullName, CHARINDEX('' '', LTRIM(RTRIM(FullName))) + 1, LEN(FullName))))
            ELSE ''''
        END,
        MiddleName = CASE 
            WHEN LEN(LTRIM(RTRIM(FullName))) - LEN(REPLACE(LTRIM(RTRIM(FullName)), '' '', '''')) >= 2
            THEN LTRIM(RTRIM(SUBSTRING(FullName, 
                CHARINDEX('' '', LTRIM(RTRIM(FullName)), CHARINDEX('' '', LTRIM(RTRIM(FullName))) + 1) + 1, 
                LEN(FullName))))
            ELSE NULL
        END
    WHERE FullName IS NOT NULL AND FullName <> '''';
    
    -- Показываем пользователей с несуществующими ролями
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
        NULL AS Email,
        NULL AS Phone,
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
    IF OBJECT_ID('tempdb..#TempUsers') IS NOT NULL DROP TABLE #TempUsers;
END CATCH
GO

-- ============================================
-- 3. ИМПОРТ ТОВАРОВ (Products)
-- ============================================
-- Структура Excel: Артикул, Наименование товара, Единица измерения, Цена, Поставщик, 
--                  Производитель, Категория товара, Описание товара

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
        ISNULL([Наименование товара], '''') AS Name,
        ISNULL([Категория товара], '''') AS CategoryName,
        ISNULL([Производитель], '''') AS ManufacturerName,
        ISNULL([Поставщик], '''') AS SupplierName,
        ISNULL([Единица измерения], '''') AS UnitName,
        ISNULL([Описание товара], '''') AS Description,
        CAST(ISNULL([Цена], 0) AS DECIMAL(18,2)) AS BasePrice,
        NULL AS Gender
    FROM OPENROWSET(
        ''Microsoft.ACE.OLEDB.12.0'',
        ''Excel 12.0;Database=' + REPLACE(@FilePath3, '''', '''''') + ';HDR=YES;IMEX=1'',
        ''SELECT * FROM [Лист1$]''
    )
    WHERE [Артикул] IS NOT NULL AND [Артикул] <> '''';';
    
    EXEC sp_executesql @SQL3;
    
    -- Показываем товары с несуществующими категориями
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
    
    -- Показываем товары с несуществующими единицами измерения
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
    IF OBJECT_ID('tempdb..#TempProducts') IS NOT NULL DROP TABLE #TempProducts;
END CATCH
GO

-- ============================================
-- 4. ИМПОРТ ЗАКАЗОВ (Orders и OrderItems)
-- ============================================
-- Структура Excel: Номер заказа, Артикул заказа, Дата заказа, Статус заказа,
--                  Адрес пункта выдачи, ФИО авторизированного клиента

BEGIN TRY
    PRINT '========================================';
    PRINT '4. Импорт заказов (Orders и OrderItems)...';
    PRINT '========================================';
    
    IF OBJECT_ID('tempdb..#TempOrders') IS NOT NULL DROP TABLE #TempOrders;
    
    CREATE TABLE #TempOrders (
        OrderNumber NVARCHAR(50),
        UserFullName NVARCHAR(300),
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
    INSERT INTO #TempOrders (OrderNumber, UserFullName, OrderDate, StatusName, Comment, ProductSKU, Quantity, UnitPrice, DiscountPercent)
    SELECT 
        ISNULL([Номер заказа], '''') AS OrderNumber,
        ISNULL([ФИО авторизированного клиента], '''') AS UserFullName,
        CAST(ISNULL([Дата заказа], GETDATE()) AS DATETIME2) AS OrderDate,
        ISNULL([Статус заказа], '''') AS StatusName,
        ISNULL([Адрес пункта выдачи], '''') AS Comment,
        ISNULL([Артикул заказа], '''') AS ProductSKU,
        1 AS Quantity,
        0 AS UnitPrice,
        0 AS DiscountPercent
    FROM OPENROWSET(
        ''Microsoft.ACE.OLEDB.12.0'',
        ''Excel 12.0;Database=' + REPLACE(@FilePath4, '''', '''''') + ';HDR=YES;IMEX=1'',
        ''SELECT * FROM [Лист1$]''
    )
    WHERE [Номер заказа] IS NOT NULL AND [Номер заказа] <> '''';';
    
    EXEC sp_executesql @SQL4;
    
    -- Показываем заказы с несуществующими пользователями (по ФИО)
    IF EXISTS (
        SELECT 1 FROM #TempOrders t 
        WHERE NOT EXISTS (
            SELECT 1 FROM Users u 
            WHERE LTRIM(RTRIM(u.FirstName + '' '' + u.LastName + ISNULL('' '' + u.MiddleName, '''')))) = LTRIM(RTRIM(t.UserFullName))
               OR LTRIM(RTRIM(u.FirstName + '' '' + u.LastName)) = LTRIM(RTRIM(t.UserFullName))
        )
        AND t.UserFullName <> ''
    )
    BEGIN
        PRINT 'ВНИМАНИЕ: Найдены заказы с несуществующими пользователями (по ФИО):';
        SELECT DISTINCT UserFullName 
        FROM #TempOrders t 
        WHERE NOT EXISTS (
            SELECT 1 FROM Users u 
            WHERE LTRIM(RTRIM(u.FirstName + '' '' + u.LastName + ISNULL('' '' + u.MiddleName, '''')))) = LTRIM(RTRIM(t.UserFullName))
               OR LTRIM(RTRIM(u.FirstName + '' '' + u.LastName)) = LTRIM(RTRIM(t.UserFullName))
        )
          AND UserFullName <> '';
    END
    
    -- Показываем заказы с несуществующими статусами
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
    
    -- Показываем позиции заказов с несуществующими товарами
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
    
    -- Вставляем заказы (ищем пользователя по ФИО)
    INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt)
    SELECT DISTINCT
        t.OrderNumber,
        u.UserID,
        t.OrderDate,
        os.StatusID,
        NULLIF(t.Comment, '') AS Comment,
        -- Рассчитываем общую сумму заказа из всех позиций
        ISNULL((
            SELECT SUM(ISNULL(p.BasePrice, 0) * t2.Quantity * (1 - ISNULL(t2.DiscountPercent, 0) / 100.0))
            FROM #TempOrders t2
            INNER JOIN Products p ON p.SKU = t2.ProductSKU
            WHERE t2.OrderNumber = t.OrderNumber
        ), 0) AS TotalAmount,
        t.OrderDate AS CreatedAt
    FROM #TempOrders t
    INNER JOIN Users u ON (
        LTRIM(RTRIM(u.FirstName + '' '' + u.LastName + ISNULL('' '' + u.MiddleName, '''')))) = LTRIM(RTRIM(t.UserFullName))
        OR LTRIM(RTRIM(u.FirstName + '' '' + u.LastName)) = LTRIM(RTRIM(t.UserFullName))
    )
    INNER JOIN OrderStatuses os ON os.StatusName = t.StatusName
    WHERE t.OrderNumber IS NOT NULL 
      AND t.OrderNumber <> ''
      AND NOT EXISTS (SELECT 1 FROM Orders WHERE OrderNumber = t.OrderNumber);
    
    PRINT 'Импортировано заказов: ' + CAST(@@ROWCOUNT AS NVARCHAR(10));
    
    -- Вставляем позиции заказов (используем цену из Products)
    INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent)
    SELECT 
        o.OrderID,
        p.ProductID,
        t.Quantity,
        p.BasePrice AS UnitPrice,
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
