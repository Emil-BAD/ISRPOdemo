-- ============================================
-- ГОТОВЫЕ INSERT VALUES ЗАПРОСЫ
-- Создано на основе данных из Excel файлов
-- ============================================

USE ShoeStoreDB;
GO

-- ============================================
-- 0. ЗАПОЛНЕНИЕ СПРАВОЧНИКОВ (если их еще нет)
-- ============================================

-- Единицы измерения
IF NOT EXISTS (SELECT 1 FROM Units WHERE UnitName = 'шт.')
    INSERT INTO Units (UnitName) VALUES ('шт.');

-- Категории
IF NOT EXISTS (SELECT 1 FROM Categories WHERE CategoryName = 'Женская обувь')
    INSERT INTO Categories (CategoryName, Description) VALUES ('Женская обувь', 'Женская обувь');

IF NOT EXISTS (SELECT 1 FROM Categories WHERE CategoryName = 'Мужская обувь')
    INSERT INTO Categories (CategoryName, Description) VALUES ('Мужская обувь', 'Мужская обувь');

-- Производители
IF NOT EXISTS (SELECT 1 FROM Manufacturers WHERE Name = 'Kari')
    INSERT INTO Manufacturers (Name) VALUES ('Kari');

IF NOT EXISTS (SELECT 1 FROM Manufacturers WHERE Name = 'Marco Tozzi')
    INSERT INTO Manufacturers (Name) VALUES ('Marco Tozzi');

IF NOT EXISTS (SELECT 1 FROM Manufacturers WHERE Name = 'Рос')
    INSERT INTO Manufacturers (Name) VALUES ('Рос');

IF NOT EXISTS (SELECT 1 FROM Manufacturers WHERE Name = 'Rieker')
    INSERT INTO Manufacturers (Name) VALUES ('Rieker');

IF NOT EXISTS (SELECT 1 FROM Manufacturers WHERE Name = 'Alessio Nesca')
    INSERT INTO Manufacturers (Name) VALUES ('Alessio Nesca');

IF NOT EXISTS (SELECT 1 FROM Manufacturers WHERE Name = 'CROSBY')
    INSERT INTO Manufacturers (Name) VALUES ('CROSBY');

-- Поставщики
IF NOT EXISTS (SELECT 1 FROM Suppliers WHERE Name = 'Kari')
    INSERT INTO Suppliers (Name) VALUES ('Kari');

IF NOT EXISTS (SELECT 1 FROM Suppliers WHERE Name = 'Обувь для вас')
    INSERT INTO Suppliers (Name) VALUES ('Обувь для вас');

-- Статусы заказов
IF NOT EXISTS (SELECT 1 FROM OrderStatuses WHERE StatusName = 'Завершен')
    INSERT INTO OrderStatuses (StatusName) VALUES ('Завершен');

IF NOT EXISTS (SELECT 1 FROM OrderStatuses WHERE StatusName = 'Новый')
    INSERT INTO OrderStatuses (StatusName) VALUES ('Новый');
GO

-- ============================================
-- 1. ВСТАВКА ПУНКТОВ ВЫДАЧИ (Warehouses)
-- ============================================

INSERT INTO Warehouses (WarehouseName, Address) VALUES ('420151, г. Лесной, ул. Вишневая, 32', '420151, г. Лесной, ул. Вишневая, 32');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('125061, г. Лесной, ул. Подгорная, 8', '125061, г. Лесной, ул. Подгорная, 8');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('630370, г. Лесной, ул. Шоссейная, 24', '630370, г. Лесной, ул. Шоссейная, 24');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('400562, г. Лесной, ул. Зеленая, 32', '400562, г. Лесной, ул. Зеленая, 32');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('614510, г. Лесной, ул. Маяковского, 47', '614510, г. Лесной, ул. Маяковского, 47');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('410542, г. Лесной, ул. Светлая, 46', '410542, г. Лесной, ул. Светлая, 46');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('620839, г. Лесной, ул. Цветочная, 8', '620839, г. Лесной, ул. Цветочная, 8');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('443890, г. Лесной, ул. Коммунистическая, 1', '443890, г. Лесной, ул. Коммунистическая, 1');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('603379, г. Лесной, ул. Спортивная, 46', '603379, г. Лесной, ул. Спортивная, 46');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('603721, г. Лесной, ул. Гоголя, 41', '603721, г. Лесной, ул. Гоголя, 41');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('410172, г. Лесной, ул. Северная, 13', '410172, г. Лесной, ул. Северная, 13');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('614611, г. Лесной, ул. Молодежная, 50', '614611, г. Лесной, ул. Молодежная, 50');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('454311, г.Лесной, ул. Новая, 19', '454311, г.Лесной, ул. Новая, 19');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('660007, г.Лесной, ул. Октябрьская, 19', '660007, г.Лесной, ул. Октябрьская, 19');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('603036, г. Лесной, ул. Садовая, 4', '603036, г. Лесной, ул. Садовая, 4');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('394060, г.Лесной, ул. Фрунзе, 43', '394060, г.Лесной, ул. Фрунзе, 43');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('410661, г. Лесной, ул. Школьная, 50', '410661, г. Лесной, ул. Школьная, 50');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('625590, г. Лесной, ул. Коммунистическая, 20', '625590, г. Лесной, ул. Коммунистическая, 20');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('625683, г. Лесной, ул. 8 Марта', '625683, г. Лесной, ул. 8 Марта');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('450983, г.Лесной, ул. Комсомольская, 26', '450983, г.Лесной, ул. Комсомольская, 26');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('394782, г. Лесной, ул. Чехова, 3', '394782, г. Лесной, ул. Чехова, 3');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('603002, г. Лесной, ул. Дзержинского, 28', '603002, г. Лесной, ул. Дзержинского, 28');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('450558, г. Лесной, ул. Набережная, 30', '450558, г. Лесной, ул. Набережная, 30');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('344288, г. Лесной, ул. Чехова, 1', '344288, г. Лесной, ул. Чехова, 1');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('614164, г.Лесной,  ул. Степная, 30', '614164, г.Лесной,  ул. Степная, 30');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('394242, г. Лесной, ул. Коммунистическая, 43', '394242, г. Лесной, ул. Коммунистическая, 43');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('660540, г. Лесной, ул. Солнечная, 25', '660540, г. Лесной, ул. Солнечная, 25');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('125837, г. Лесной, ул. Шоссейная, 40', '125837, г. Лесной, ул. Шоссейная, 40');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('125703, г. Лесной, ул. Партизанская, 49', '125703, г. Лесной, ул. Партизанская, 49');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('625283, г. Лесной, ул. Победы, 46', '625283, г. Лесной, ул. Победы, 46');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('614753, г. Лесной, ул. Полевая, 35', '614753, г. Лесной, ул. Полевая, 35');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('426030, г. Лесной, ул. Маяковского, 44', '426030, г. Лесной, ул. Маяковского, 44');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('450375, г. Лесной ул. Клубная, 44', '450375, г. Лесной ул. Клубная, 44');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('625560, г. Лесной, ул. Некрасова, 12', '625560, г. Лесной, ул. Некрасова, 12');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('630201, г. Лесной, ул. Комсомольская, 17', '630201, г. Лесной, ул. Комсомольская, 17');
INSERT INTO Warehouses (WarehouseName, Address) VALUES ('190949, г. Лесной, ул. Мичурина, 26', '190949, г. Лесной, ул. Мичурина, 26');
GO

-- ============================================
-- 2. ВСТАВКА ПОЛЬЗОВАТЕЛЕЙ (Users)
-- Пароли хэшируются SHA256
-- ВАЖНО: Используем "Клиент" вместо "Авторизированный клиент"
-- ============================================

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('94d5ous@gmail.com', HASHBYTES('SHA2_256', 'uzWC67'), 'Никифорова', 'Весения', 'Николаевна', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Администратор'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('uth4iz@mail.com', HASHBYTES('SHA2_256', '2L6KZG'), 'Сазонов', 'Руслан', 'Германович', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Администратор'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('yzls62@outlook.com', HASHBYTES('SHA2_256', 'JlFRCZ'), 'Одинцов', 'Серафим', 'Артёмович', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Администратор'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('1diph5e@tutanota.com', HASHBYTES('SHA2_256', '8ntwUp'), 'Степанов', 'Михаил', 'Артёмович', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Менеджер'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('tjde7c@yahoo.com', HASHBYTES('SHA2_256', 'YOyhfR'), 'Ворсин', 'Петр', 'Евгеньевич', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Менеджер'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('wpmrc3do@tutanota.com', HASHBYTES('SHA2_256', 'RSbvHv'), 'Старикова', 'Елена', 'Павловна', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Менеджер'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('5d4zbu@tutanota.com', HASHBYTES('SHA2_256', 'rwVDh9'), 'Михайлюк', 'Анна', 'Вячеславовна', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Клиент'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('ptec8ym@yahoo.com', HASHBYTES('SHA2_256', 'LdNyos'), 'Ситдикова', 'Елена', 'Анатольевна', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Клиент'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('1qz4kw@mail.com', HASHBYTES('SHA2_256', 'gynQMT'), 'Ворсин', 'Петр', 'Евгеньевич', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Клиент'), 1, GETDATE());

INSERT INTO Users (Login, PasswordHash, FirstName, LastName, MiddleName, Email, Phone, RoleID, IsActive, CreatedAt) 
VALUES ('4np6se@mail.com', HASHBYTES('SHA2_256', 'AtnDjr'), 'Старикова', 'Елена', 'Павловна', NULL, NULL, (SELECT RoleID FROM Roles WHERE RoleName = 'Клиент'), 1, GETDATE());
GO

-- ============================================
-- 3. ВСТАВКА ТОВАРОВ (Products)
-- ============================================

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('А112Т4', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Kari'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Женские Ботинки демисезонные kari', 4990.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('F635R4', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Marco Tozzi'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Ботинки Marco Tozzi женские демисезонные, размер 39, цвет бежевый', 3244.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('H782T5', 'Туфли', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Kari'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Туфли kari мужские классика MYZ21AW-450A, размер 43, цвет: черный', 4499.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('G783F5', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Рос'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Мужские ботинки Рос-Обувь кожаные с натуральным мехом', 5900.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('J384T6', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'B3430/14 Полуботинки мужские Rieker', 3800.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('D572U8', 'Кроссовки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Рос'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), '129615-4 Кроссовки мужские', 4100.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('F572H7', 'Туфли', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Marco Tozzi'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Туфли Marco Tozzi женские летние, размер 39, цвет черный', 2700.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('D329H3', 'Полуботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Alessio Nesca'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Полуботинки Alessio Nesca женские 3-30797-47, размер 37, цвет: бордовый', 1890.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('B320R5', 'Туфли', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Туфли Rieker женские демисезонные, размер 41, цвет коричневый', 4300.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('G432E4', 'Туфли', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Kari'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Туфли kari женские TR-YR-413017, размер 37, цвет: черный', 2800.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('S213E3', 'Полуботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'CROSBY'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), '407700/01-01 Полуботинки мужские CROSBY', 2156.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('E482R4', 'Полуботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Kari'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Полуботинки kari женские MYZ20S-149, размер 41, цвет: черный', 1800.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('S634B5', 'Кеды', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'CROSBY'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Кеды Caprice мужские демисезонные, размер 42, цвет черный', 5500.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('K345R4', 'Полуботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'CROSBY'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), '407700/01-02 Полуботинки мужские CROSBY', 2100.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('O754F4', 'Туфли', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Туфли женские демисезонные Rieker артикул 55073-68/37', 5400.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('G531F4', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Kari'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Ботинки женские зимние ROMER арт. 893167-01 Черный', 6600.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('J542F5', 'Тапочки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Kari'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Тапочки мужские Арт.70701-55-67син р.41', 500.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('B431R5', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Мужские кожаные ботинки/мужские ботинки', 2700.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('P764G4', 'Туфли', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'CROSBY'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Туфли женские, ARGO, размер 38', 6800.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('C436G5', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Alessio Nesca'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Ботинки женские, ARGO, размер 40', 10200.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('F427R5', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Ботинки на молнии с декоративной пряжкой FRAU', 11800.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('N457T5', 'Полуботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'CROSBY'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Полуботинки Ботинки черные зимние, мех', 4600.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('D364R4', 'Туфли', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Kari'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Туфли Luiza Belly женские Kate-lazo черные из натуральной замши', 12400.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('S326R5', 'Тапочки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'CROSBY'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Мужские кожаные тапочки "Профиль С.Дали" ', 9900.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('L754R4', 'Полуботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Kari'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Полуботинки kari женские WB2020SS-26, размер 38, цвет: черный', 1700.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('M542T5', 'Кроссовки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Кроссовки мужские TOFA', 2800.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('D268G5', 'Туфли', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Туфли Rieker женские демисезонные, размер 36, цвет коричневый', 4399.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('T324F5', 'Сапоги', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'CROSBY'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Сапоги замша Цвет: синий', 4699.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('K358H6', 'Тапочки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Мужская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Kari'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Тапочки мужские син р.41', 599.00, NULL, 1, GETDATE());

INSERT INTO Products (SKU, Name, CategoryID, ManufacturerID, SupplierID, UnitID, Description, BasePrice, Gender, IsActive, CreatedAt) 
VALUES ('H535R5', 'Ботинки', (SELECT CategoryID FROM Categories WHERE CategoryName = 'Женская обувь'), (SELECT ManufacturerID FROM Manufacturers WHERE Name = 'Rieker'), (SELECT SupplierID FROM Suppliers WHERE Name = 'Обувь для вас'), (SELECT UnitID FROM Units WHERE UnitName = 'шт.'), 'Женские Ботинки демисезонные', 2300.00, NULL, 1, GETDATE());
GO

-- ============================================
-- 4. ВСТАВКА ЗАКАЗОВ (Orders)
-- ============================================

-- Заказ 1: А112Т4, 2, F635R4, 2
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '1', 
    (SELECT UserID FROM Users WHERE FirstName = 'Степанов' AND LastName = 'Михаил' AND MiddleName = 'Артёмович'), 
    '2025-02-27', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Завершен'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 1), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'А112Т4') * 2, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'F635R4') * 2, 0), 
    '2025-02-27';

-- Заказ 2: H782T5, 1, G783F5, 1
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '2', 
    (SELECT UserID FROM Users WHERE FirstName = 'Никифорова' AND LastName = 'Весения' AND MiddleName = 'Николаевна'), 
    '2022-09-28', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Завершен'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 11), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'H782T5') * 1, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'G783F5') * 1, 0), 
    '2022-09-28';

-- Заказ 3: J384T6, 10, D572U8, 10
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '3', 
    (SELECT UserID FROM Users WHERE FirstName = 'Сазонов' AND LastName = 'Руслан' AND MiddleName = 'Германович'), 
    '2025-03-21', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Завершен'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 2), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'J384T6') * 10, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'D572U8') * 10, 0), 
    '2025-03-21';

-- Заказ 4: F572H7, 5, D329H3, 4
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '4', 
    (SELECT UserID FROM Users WHERE FirstName = 'Одинцов' AND LastName = 'Серафим' AND MiddleName = 'Артёмович'), 
    '2025-02-20', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Завершен'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 11), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'F572H7') * 5, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'D329H3') * 4, 0), 
    '2025-02-20';

-- Заказ 5: А112Т4, 2, F635R4, 2
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '5', 
    (SELECT UserID FROM Users WHERE FirstName = 'Степанов' AND LastName = 'Михаил' AND MiddleName = 'Артёмович'), 
    '2025-03-17', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Завершен'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 2), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'А112Т4') * 2, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'F635R4') * 2, 0), 
    '2025-03-17';

-- Заказ 6: H782T5, 1, G783F5, 1
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '6', 
    (SELECT UserID FROM Users WHERE FirstName = 'Никифорова' AND LastName = 'Весения' AND MiddleName = 'Николаевна'), 
    '2025-03-01', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Завершен'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 15), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'H782T5') * 1, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'G783F5') * 1, 0), 
    '2025-03-01';

-- Заказ 7: J384T6, 10, D572U8, 10
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '7', 
    (SELECT UserID FROM Users WHERE FirstName = 'Сазонов' AND LastName = 'Руслан' AND MiddleName = 'Германович'), 
    '2025-02-28', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Завершен'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 3), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'J384T6') * 10, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'D572U8') * 10, 0), 
    '2025-02-28';

-- Заказ 8: F572H7, 5, D329H3, 4
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '8', 
    (SELECT UserID FROM Users WHERE FirstName = 'Одинцов' AND LastName = 'Серафим' AND MiddleName = 'Артёмович'), 
    '2025-03-31', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Новый'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 19), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'F572H7') * 5, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'D329H3') * 4, 0), 
    '2025-03-31';

-- Заказ 9: B320R5, 5, G432E4, 1
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '9', 
    (SELECT UserID FROM Users WHERE FirstName = 'Степанов' AND LastName = 'Михаил' AND MiddleName = 'Артёмович'), 
    '2025-04-02', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Новый'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 5), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'B320R5') * 5, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'G432E4') * 1, 0), 
    '2025-04-02';

-- Заказ 10: S213E3, 5, E482R4, 5
INSERT INTO Orders (OrderNumber, UserID, OrderDate, StatusID, Comment, TotalAmount, CreatedAt) 
SELECT '10', 
    (SELECT UserID FROM Users WHERE FirstName = 'Степанов' AND LastName = 'Михаил' AND MiddleName = 'Артёмович'), 
    '2025-04-03', 
    (SELECT StatusID FROM OrderStatuses WHERE StatusName = 'Новый'), 
    (SELECT WarehouseName FROM Warehouses WHERE WarehouseID = 19), 
    ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'S213E3') * 5, 0) + ISNULL((SELECT BasePrice FROM Products WHERE SKU = 'E482R4') * 5, 0), 
    '2025-04-03';
GO

-- ============================================
-- 5. ВСТАВКА ПОЗИЦИЙ ЗАКАЗОВ (OrderItems)
-- ============================================

-- Заказ 1
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '1'), (SELECT ProductID FROM Products WHERE SKU = 'А112Т4'), 2, (SELECT BasePrice FROM Products WHERE SKU = 'А112Т4'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '1'), (SELECT ProductID FROM Products WHERE SKU = 'F635R4'), 2, (SELECT BasePrice FROM Products WHERE SKU = 'F635R4'), 0;

-- Заказ 2
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '2'), (SELECT ProductID FROM Products WHERE SKU = 'H782T5'), 1, (SELECT BasePrice FROM Products WHERE SKU = 'H782T5'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '2'), (SELECT ProductID FROM Products WHERE SKU = 'G783F5'), 1, (SELECT BasePrice FROM Products WHERE SKU = 'G783F5'), 0;

-- Заказ 3
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '3'), (SELECT ProductID FROM Products WHERE SKU = 'J384T6'), 10, (SELECT BasePrice FROM Products WHERE SKU = 'J384T6'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '3'), (SELECT ProductID FROM Products WHERE SKU = 'D572U8'), 10, (SELECT BasePrice FROM Products WHERE SKU = 'D572U8'), 0;

-- Заказ 4
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '4'), (SELECT ProductID FROM Products WHERE SKU = 'F572H7'), 5, (SELECT BasePrice FROM Products WHERE SKU = 'F572H7'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '4'), (SELECT ProductID FROM Products WHERE SKU = 'D329H3'), 4, (SELECT BasePrice FROM Products WHERE SKU = 'D329H3'), 0;

-- Заказ 5
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '5'), (SELECT ProductID FROM Products WHERE SKU = 'А112Т4'), 2, (SELECT BasePrice FROM Products WHERE SKU = 'А112Т4'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '5'), (SELECT ProductID FROM Products WHERE SKU = 'F635R4'), 2, (SELECT BasePrice FROM Products WHERE SKU = 'F635R4'), 0;

-- Заказ 6
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '6'), (SELECT ProductID FROM Products WHERE SKU = 'H782T5'), 1, (SELECT BasePrice FROM Products WHERE SKU = 'H782T5'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '6'), (SELECT ProductID FROM Products WHERE SKU = 'G783F5'), 1, (SELECT BasePrice FROM Products WHERE SKU = 'G783F5'), 0;

-- Заказ 7
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '7'), (SELECT ProductID FROM Products WHERE SKU = 'J384T6'), 10, (SELECT BasePrice FROM Products WHERE SKU = 'J384T6'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '7'), (SELECT ProductID FROM Products WHERE SKU = 'D572U8'), 10, (SELECT BasePrice FROM Products WHERE SKU = 'D572U8'), 0;

-- Заказ 8
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '8'), (SELECT ProductID FROM Products WHERE SKU = 'F572H7'), 5, (SELECT BasePrice FROM Products WHERE SKU = 'F572H7'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '8'), (SELECT ProductID FROM Products WHERE SKU = 'D329H3'), 4, (SELECT BasePrice FROM Products WHERE SKU = 'D329H3'), 0;

-- Заказ 9
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '9'), (SELECT ProductID FROM Products WHERE SKU = 'B320R5'), 5, (SELECT BasePrice FROM Products WHERE SKU = 'B320R5'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '9'), (SELECT ProductID FROM Products WHERE SKU = 'G432E4'), 1, (SELECT BasePrice FROM Products WHERE SKU = 'G432E4'), 0;

-- Заказ 10
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '10'), (SELECT ProductID FROM Products WHERE SKU = 'S213E3'), 5, (SELECT BasePrice FROM Products WHERE SKU = 'S213E3'), 0;

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, DiscountPercent) 
SELECT (SELECT OrderID FROM Orders WHERE OrderNumber = '10'), (SELECT ProductID FROM Products WHERE SKU = 'E482R4'), 5, (SELECT BasePrice FROM Products WHERE SKU = 'E482R4'), 0;
GO

PRINT '========================================';
PRINT 'ВСЕ ДАННЫЕ УСПЕШНО ВСТАВЛЕНЫ!';
PRINT '========================================';
GO
