-- ============================================
-- INSERT ДЛЯ ТАБЛИЦЫ ProductImages
-- Заполнение изображений товаров на основе импорта
-- ============================================

USE ShoeStoreDB;
GO

-- Вставка изображений для товаров
INSERT INTO ProductImages (ProductID, ImagePath, IsMain, AltText, CreatedAt)
VALUES
    -- А112Т4 -> ProductID 34 -> 1.jpg
    (34, N'1.jpg', 1, N'Женские Ботинки демисезонные kari', GETDATE()),
    
    -- F635R4 -> ProductID 35 -> 2.jpg
    (35, N'2.jpg', 1, N'Ботинки Marco Tozzi женские демисезонные', GETDATE()),
    
    -- H782T5 -> ProductID 36 -> 3.jpg
    (36, N'3.jpg', 1, N'Туфли kari мужские классика', GETDATE()),
    
    -- G783F5 -> ProductID 37 -> 4.jpg
    (37, N'4.jpg', 1, N'Мужские ботинки Рос-Обувь кожаные', GETDATE()),
    
    -- J384T6 -> ProductID 38 -> 5.jpg
    (38, N'5.jpg', 1, N'Полуботинки мужские Rieker', GETDATE()),
    
    -- D572U8 -> ProductID 39 -> 6.jpg
    (39, N'6.jpg', 1, N'Кроссовки мужские', GETDATE()),
    
    -- F572H7 -> ProductID 40 -> 7.jpg
    (40, N'7.jpg', 1, N'Туфли Marco Tozzi женские летние', GETDATE()),
    
    -- D329H3 -> ProductID 41 -> 8.jpg
    (41, N'8.jpg', 1, N'Полуботинки Alessio Nesca женские', GETDATE()),
    
    -- B320R5 -> ProductID 42 -> 9.jpg
    (42, N'9.jpg', 1, N'Туфли Rieker женские демисезонные', GETDATE()),
    
    -- G432E4 -> ProductID 43 -> 10.jpg
    (43, N'10.jpg', 1, N'Туфли kari женские', GETDATE());

GO

-- Проверка вставленных данных
SELECT 
    pi.ImageID,
    pi.ProductID,
    p.SKU,
    p.Name AS ProductName,
    pi.ImagePath,
    pi.IsMain,
    pi.AltText,
    pi.CreatedAt
FROM ProductImages pi
INNER JOIN Products p ON pi.ProductID = p.ProductID
ORDER BY pi.ProductID;

GO

PRINT 'ИЗОБРАЖЕНИЯ ТОВАРОВ УСПЕШНО ДОБАВЛЕНЫ!';
GO

