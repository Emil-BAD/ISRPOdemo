USE ShoeStoreDB;
GO

-- Включаем Ad Hoc Distributed Queries
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure 'Ad Hoc Distributed Queries', 1;
RECONFIGURE;
GO

PRINT '========================================';
PRINT 'ПРОВЕРКА ДОСТУПНОСТИ EXCEL ФАЙЛОВ';
PRINT '========================================';
GO

-- 1. Проверка файла: Пункты выдачи
BEGIN TRY
    PRINT '';
    PRINT '1. Проверка файла: Пункты выдачи_import.xlsx';
    SELECT TOP 1 * 
    FROM OPENROWSET(
        'Microsoft.ACE.OLEDB.12.0',
        'Excel 12.0;Database=C:\Users\hat-p\OneDrive\Рабочий стол\demo\Пункты выдачи_import.xlsx;HDR=YES;IMEX=1',
        'SELECT * FROM [Лист1$]'
    );
    PRINT '✓ Лист Лист1$ найден и доступен';
END TRY
BEGIN CATCH
    PRINT '✗ Ошибка при чтении Лист1$: ' + ERROR_MESSAGE();
END CATCH

-- 2. Проверка файла: Пользователи
BEGIN TRY
    PRINT '';
    PRINT '2. Проверка файла: user_import.xlsx';
    SELECT TOP 1 * 
    FROM OPENROWSET(
        'Microsoft.ACE.OLEDB.12.0',
        'Excel 12.0;Database=C:\Users\hat-p\OneDrive\Рабочий стол\demo\user_import.xlsx;HDR=YES;IMEX=1',
        'SELECT * FROM [Лист1$]'
    );
    PRINT '✓ Лист Лист1$ найден и доступен';
END TRY
BEGIN CATCH
    PRINT '✗ Ошибка при чтении Лист1$: ' + ERROR_MESSAGE();
END CATCH

-- 3. Проверка файла: Товары
BEGIN TRY
    PRINT '';
    PRINT '3. Проверка файла: Tovar.xlsx';
    SELECT TOP 1 * 
    FROM OPENROWSET(
        'Microsoft.ACE.OLEDB.12.0',
        'Excel 12.0;Database=C:\Users\hat-p\OneDrive\Рабочий стол\demo\Tovar.xlsx;HDR=YES;IMEX=1',
        'SELECT * FROM [Лист1$]'
    );
    PRINT '✓ Лист Лист1$ найден и доступен';
END TRY
BEGIN CATCH
    PRINT '✗ Ошибка при чтении Лист1$: ' + ERROR_MESSAGE();
END CATCH

-- 4. Проверка файла: Заказы
BEGIN TRY
    PRINT '';
    PRINT '4. Проверка файла: Заказ_import.xlsx';
    SELECT TOP 1 * 
    FROM OPENROWSET(
        'Microsoft.ACE.OLEDB.12.0',
        'Excel 12.0;Database=C:\Users\hat-p\OneDrive\Рабочий стол\demo\Заказ_import.xlsx;HDR=YES;IMEX=1',
        'SELECT * FROM [Лист1$]'
    );
    PRINT '✓ Лист Лист1$ найден и доступен';
END TRY
BEGIN CATCH
    PRINT '✗ Ошибка при чтении Лист1$: ' + ERROR_MESSAGE();
END CATCH

-- Отключаем Ad Hoc Distributed Queries
EXEC sp_configure 'Ad Hoc Distributed Queries', 0;
RECONFIGURE;
EXEC sp_configure 'show advanced options', 0;
RECONFIGURE;
GO

PRINT '';
PRINT '========================================';
PRINT 'ПРОВЕРКА ЗАВЕРШЕНА';
PRINT '========================================';
PRINT '';
PRINT 'ВНИМАНИЕ: Если все файлы показывают ошибки, проверьте:';
PRINT '1. Установлен ли Microsoft Access Database Engine';
PRINT '2. Правильность путей к файлам';
PRINT '3. Права доступа SQL Server к файлам';
PRINT '4. Закрыты ли файлы в Excel';
PRINT '5. Имена листов в Excel файлах (должны быть Лист1)';
GO
