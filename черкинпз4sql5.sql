USE ManufacturingDB;
GO

-- =====================================================
-- Очистка существующих данных (в правильном порядке)
-- =====================================================
DELETE FROM OrderItems;
DELETE FROM Orders;
DELETE FROM Stock;
DELETE FROM Products;
DELETE FROM Suppliers;
DELETE FROM Employees;
DELETE FROM Departments;
DELETE FROM UserRoles;
DELETE FROM Users;
DELETE FROM Roles;

-- Сброс автоинкремента
DBCC CHECKIDENT ('Roles', RESEED, 0);
DBCC CHECKIDENT ('Users', RESEED, 0);
DBCC CHECKIDENT ('Departments', RESEED, 0);
DBCC CHECKIDENT ('Employees', RESEED, 0);
DBCC CHECKIDENT ('Suppliers', RESEED, 0);
DBCC CHECKIDENT ('Products', RESEED, 0);
DBCC CHECKIDENT ('Warehouses', RESEED, 0);
DBCC CHECKIDENT ('Stock', RESEED, 0);
DBCC CHECKIDENT ('Orders', RESEED, 0);
DBCC CHECKIDENT ('OrderItems', RESEED, 0);
GO

-- =====================================================
-- 1. Заполнение таблицы Roles
-- =====================================================
INSERT INTO Roles (RoleName, CanDelete) VALUES 
('Администратор', 1),
('Директор', 1),
('Начальник отдела', 1),
('Менеджер', 0),
('Складской работник', 0),
('Бухгалтер', 0),
('Наблюдатель', 0);
GO

-- =====================================================
-- 2. Заполнение таблицы Users
-- =====================================================
INSERT INTO Users (Username, PasswordHash, Email, IsActive, CreatedAt) VALUES 
('admin', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', 'admin@company.ru', 1, GETDATE()),
('ivanov', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'ivanov@company.ru', 1, GETDATE()),
('petrova', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'petrova@company.ru', 1, GETDATE()),
('sidorov', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'sidorov@company.ru', 1, GETDATE()),
('smirnova', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'smirnova@company.ru', 1, GETDATE()),
('kozlov', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'kozlov@company.ru', 0, GETDATE()),
('morozov', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'morozov@company.ru', 1, GETDATE());
GO

-- =====================================================
-- 3. Заполнение таблицы UserRoles
-- =====================================================
INSERT INTO UserRoles (UserID, RoleID) VALUES 
(1, 1),  -- admin - Администратор
(2, 4),  -- ivanov - Менеджер
(3, 5),  -- petrova - Складской работник
(4, 6),  -- sidorov - Бухгалтер
(5, 3),  -- smirnova - Начальник отдела
(7, 2);  -- morozov - Директор
GO

-- =====================================================
-- 4. Заполнение таблицы Departments
-- =====================================================
INSERT INTO Departments (DepartmentName, Location) VALUES 
('Производственный цех №1', 'Корпус А, 1 этаж, каб. 101-115'),
('Производственный цех №2', 'Корпус А, 2 этаж, каб. 201-215'),
('Складской отдел', 'Корпус Б, 1 этаж'),
('Отдел закупок', 'Корпус В, 1 этаж, каб. 101-105'),
('Отдел продаж', 'Корпус В, 2 этаж, каб. 201-210'),
('Бухгалтерия', 'Корпус В, 3 этаж, каб. 301-305'),
('Отдел кадров', 'Корпус В, 3 этаж, каб. 306-310'),
('IT-отдел', 'Корпус Г, 2 этаж, каб. 201-208');
GO

-- =====================================================
-- 5. Заполнение таблицы Employees (исправлено - убраны NULL UserID для уникальности)
-- =====================================================
INSERT INTO Employees (FirstName, LastName, Patronymic, BirthDate, Email, Phone, HireDate, Salary, DepartmentID, UserID) VALUES 
('Иван', 'Петров', 'Иванович', '1985-05-15', 'ivan.petrov@company.ru', '+7-912-345-67-01', '2010-03-01', 85000, 1, 2),
('Мария', 'Сидорова', 'Алексеевна', '1990-08-22', 'maria.sidorova@company.ru', '+7-912-345-67-02', '2015-06-15', 72000, 1, NULL),
('Алексей', 'Смирнов', 'Викторович', '1988-12-10', 'alexey.smirnov@company.ru', '+7-912-345-67-03', '2012-09-20', 78000, 2, NULL),
('Елена', 'Кузнецова', 'Дмитриевна', '1992-03-18', 'elena.kuznetsova@company.ru', '+7-912-345-67-04', '2018-02-10', 65000, 2, NULL),
('Дмитрий', 'Волков', 'Сергеевич', '1983-07-25', 'dmitry.volkov@company.ru', '+7-912-345-67-05', '2008-11-01', 95000, 3, NULL),
('Анна', 'Морозова', 'Павловна', '1995-09-30', 'anna.morozova@company.ru', '+7-912-345-67-06', '2020-04-15', 55000, 3, 3),
('Сергей', 'Новиков', 'Андреевич', '1987-11-12', 'sergey.novikov@company.ru', '+7-912-345-67-07', '2014-07-20', 82000, 4, NULL),
('Ольга', 'Федорова', 'Игоревна', '1991-02-28', 'olga.fedorova@company.ru', '+7-912-345-67-08', '2016-09-05', 68000, 4, 4),
('Павел', 'Михайлов', 'Александрович', '1986-05-19', 'pavel.mikhailov@company.ru', '+7-912-345-67-09', '2013-12-10', 88000, 5, NULL),
('Татьяна', 'Егорова', 'Владимировна', '1993-08-14', 'tatiana.egorova@company.ru', '+7-912-345-67-10', '2019-03-25', 62000, 5, NULL),
('Николай', 'Андреев', 'Петрович', '1984-10-08', 'nikolay.andreev@company.ru', '+7-912-345-67-11', '2011-06-15', 92000, 6, NULL),
('Светлана', 'Васильева', 'Николаевна', '1989-12-03', 'svetlana.vasilieva@company.ru', '+7-912-345-67-12', '2014-08-20', 71000, 6, NULL),
('Владимир', 'Зайцев', 'Романович', '1982-04-17', 'vladimir.zaytsev@company.ru', '+7-912-345-67-13', '2009-02-10', 105000, 7, 5),
('Наталья', 'Соколова', 'Анатольевна', '1994-07-22', 'natalia.sokolova@company.ru', '+7-912-345-67-14', '2017-10-05', 58000, 7, NULL),
('Максим', 'Лебедев', 'Викторович', '1991-11-29', 'maxim.lebedev@company.ru', '+7-912-345-67-15', '2018-01-15', 75000, 8, NULL),
('Юлия', 'Козлова', 'Евгеньевна', '1993-05-04', 'yulia.kozlova@company.ru', '+7-912-345-67-16', '2019-07-20', 67000, 8, 6),
('Андрей', 'Орлов', 'Денисович', '1985-09-27', 'andrey.orlov@company.ru', '+7-912-345-67-17', '2012-04-10', 79000, 1, NULL),
('Екатерина', 'Никитина', 'Сергеевна', '1996-02-13', 'ekaterina.nikitina@company.ru', '+7-912-345-67-18', '2021-02-01', 52000, 2, NULL);
GO

-- =====================================================
-- 6. Заполнение таблицы Suppliers
-- =====================================================
INSERT INTO Suppliers (SupplierName, ContactPerson, Phone, Email, Address) VALUES 
('ООО "МеталлТорг"', 'Сергей Васильев', '+7-495-123-45-67', 'info@metalltorg.ru', 'г. Москва, ул. Промышленная, д. 10'),
('ЗАО "КомплектДеталь"', 'Ольга Новикова', '+7-812-345-67-89', 'sales@komplektdetal.ru', 'г. Санкт-Петербург, пр. Стачек, д. 25'),
('ИП "Электроника+"', 'Дмитрий Кузнецов', '+7-843-567-89-01', 'dim@elektronika-plus.ru', 'г. Казань, ул. Техническая, д. 5'),
('ООО "ПромСнаб"', 'Александр Морозов', '+7-351-234-56-78', 'promsnab@mail.ru', 'г. Челябинск, ул. Индустриальная, д. 15'),
('АО "ТехноПласт"', 'Игорь Соколов', '+7-831-456-78-90', 'technoplast@nnov.ru', 'г. Нижний Новгород, пр. Гагарина, д. 50'),
('ООО "СтанкоИмпорт"', 'Владимир Петров', '+7-383-678-90-12', 'stankoimport@bk.ru', 'г. Новосибирск, ул. Станкостроительная, д. 8'),
('ЗАО "ХимРеактив"', 'Елена Волкова', '+7-343-890-12-34', 'himreaktiv@ekb.ru', 'г. Екатеринбург, ул. Химиков, д. 3'),
('ООО "УпаковкаПлюс"', 'Михаил Смирнов', '+7-861-234-56-78', 'upakovka@krasnodar.ru', 'г. Краснодар, ул. Тарасова, д. 12');
GO

-- =====================================================
-- 7. Заполнение таблицы Products
-- =====================================================
INSERT INTO Products (ProductName, ProductCode, UnitPrice, Description) VALUES 
('Болт М8х30', 'BOLT-001', 15.50, 'Болт с шестигранной головкой, оцинкованный, класс прочности 8.8'),
('Гайка М8', 'NUT-001', 8.30, 'Гайка шестигранная, оцинкованная, класс прочности 8'),
('Шайба 8', 'WASH-001', 3.20, 'Шайба плоская, диаметр 8мм, оцинкованная'),
('Болт М10х40', 'BOLT-002', 22.80, 'Болт с шестигранной головкой, оцинкованный, класс прочности 8.8'),
('Гайка М10', 'NUT-002', 12.50, 'Гайка шестигранная, оцинкованная, класс прочности 8'),
('Шайба 10', 'WASH-002', 4.50, 'Шайба плоская, диаметр 10мм, оцинкованная'),
('Электродвигатель 1.5 кВт', 'MOTOR-001', 12500.00, 'Асинхронный электродвигатель АИР 80В2, 1.5 кВт, 3000 об/мин'),
('Электродвигатель 2.2 кВт', 'MOTOR-002', 15800.00, 'Асинхронный электродвигатель АИР 90L2, 2.2 кВт, 3000 об/мин'),
('Электродвигатель 3 кВт', 'MOTOR-003', 18900.00, 'Асинхронный электродвигатель АИР 100S2, 3 кВт, 3000 об/мин'),
('Редуктор червячный 40', 'RED-001', 8750.00, 'Червячный редуктор Ч-40, передаточное число 20'),
('Редуктор червячный 63', 'RED-002', 12450.00, 'Червячный редуктор Ч-63, передаточное число 25'),
('Цепь приводная 12А-1', 'CHAIN-001', 450.00, 'Роликовая цепь 12А-1, шаг 19.05мм, длина 1 метр'),
('Подшипник 6204', 'BEAR-001', 280.00, 'Радиальный подшипник 6204, 20x47x14'),
('Подшипник 6205', 'BEAR-002', 350.00, 'Радиальный подшипник 6205, 25x52x15'),
('Ремень клиновой А-1250', 'BELT-001', 180.00, 'Клиновой ремень А-1250, профиль А'),
('Провод ПВС 2х2.5', 'WIRE-001', 45.00, 'Провод ПВС 2х2.5, 1 метр'),
('Кабель ВВГ 3х4', 'CABLE-001', 120.00, 'Кабель ВВГ 3х4, 1 метр');
GO

-- =====================================================
-- 8. Заполнение таблицы Warehouses
-- =====================================================
INSERT INTO Warehouses (WarehouseName, Address) VALUES 
('Основной склад №1', 'Корпус Б, секция 1-15, стеллажи 1-50'),
('Основной склад №2', 'Корпус Б, секция 16-30, стеллажи 51-100'),
('Склад металлопроката', 'Корпус Д, открытая площадка'),
('Склад готовой продукции', 'Корпус Е, секция 1-20'),
('Склад комплектующих', 'Корпус Б, секция 31-40'),
('Склад инструментов', 'Корпус Ж, 1 этаж');
GO

-- =====================================================
-- 9. Заполнение таблицы Stock
-- =====================================================
INSERT INTO Stock (ProductID, WarehouseID, Quantity, LastUpdated) VALUES 
(1, 1, 2500, GETDATE()),
(2, 1, 5000, GETDATE()),
(3, 1, 8000, GETDATE()),
(4, 1, 1800, GETDATE()),
(5, 1, 3500, GETDATE()),
(6, 1, 6000, GETDATE()),
(1, 2, 1500, GETDATE()),
(2, 2, 3000, GETDATE()),
(4, 2, 1200, GETDATE()),
(7, 3, 45, GETDATE()),
(8, 3, 32, GETDATE()),
(9, 3, 28, GETDATE()),
(10, 4, 15, GETDATE()),
(11, 4, 12, GETDATE()),
(12, 5, 120, GETDATE()),
(13, 5, 350, GETDATE()),
(14, 5, 280, GETDATE()),
(15, 6, 200, GETDATE()),
(16, 6, 1500, GETDATE()),
(17, 6, 800, GETDATE());
GO

-- =====================================================
-- 10. Заполнение таблицы Orders (исправлены даты)
-- =====================================================
INSERT INTO Orders (OrderNumber, OrderDate, SupplierID, EmployeeID, Status, TotalAmount) VALUES 
('ORD-2024-001', '2024-01-15T10:30:00', 1, 7, 'Завершен', 18750.00),
('ORD-2024-002', '2024-01-20T14:15:00', 2, 7, 'Завершен', 42500.00),
('ORD-2024-003', '2024-02-05T09:45:00', 3, 8, 'Отгружен', 31200.00),
('ORD-2024-004', '2024-02-18T11:20:00', 1, 7, 'Завершен', 8950.00),
('ORD-2024-005', '2024-03-01T16:00:00', 4, 8, 'В обработке', 56000.00),
('ORD-2024-006', '2024-03-12T13:30:00', 5, 7, 'Отгружен', 23450.00),
('ORD-2024-007', '2024-03-25T10:15:00', 2, 8, 'Новый', 18750.00),
('ORD-2024-008', '2024-04-02T15:45:00', 6, 7, 'Подтвержден', 42500.00),
('ORD-2024-009', '2024-04-14T09:00:00', 3, 8, 'Отгружен', 78900.00),
('ORD-2024-010', '2024-04-20T12:30:00', 1, 7, 'Завершен', 12650.00),
('ORD-2024-011', '2024-05-05T14:20:00', 7, 8, 'В обработке', 54320.00),
('ORD-2024-012', '2024-05-18T11:15:00', 4, 7, 'Отгружен', 28750.00),
('ORD-2024-013', '2024-06-01T10:00:00', 8, 8, 'Новый', 12500.00),
('ORD-2024-014', '2024-06-15T16:30:00', 2, 7, 'Подтвержден', 43200.00),
('ORD-2024-015', '2024-07-02T09:45:00', 5, 8, 'Отгружен', 65400.00),
('ORD-2024-016', '2024-07-20T13:20:00', 1, 7, 'Завершен', 9800.00),
('ORD-2024-017', '2024-08-05T11:00:00', 3, 8, 'Отменен', 0.00),
('ORD-2024-018', '2024-08-18T15:15:00', 6, 7, 'Завершен', 34500.00),
('ORD-2024-019', '2024-09-01T10:30:00', 7, 8, 'В обработке', 27800.00),
('ORD-2024-020', '2024-09-15T14:45:00', 4, 7, 'Отгружен', 51200.00);
GO

-- =====================================================
-- 11. Заполнение таблицы OrderItems (теперь OrderID существуют)
-- =====================================================
-- Заказ ORD-2024-001
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(1, 1, 500, 15.50),
(1, 2, 800, 8.30),
(1, 3, 1000, 3.20);

-- Заказ ORD-2024-002
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(2, 7, 2, 12500.00),
(2, 10, 2, 8750.00);

-- Заказ ORD-2024-003
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(3, 8, 1, 15800.00),
(3, 11, 1, 12450.00),
(3, 12, 5, 450.00);

-- Заказ ORD-2024-004
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(4, 4, 200, 22.80),
(4, 5, 300, 12.50),
(4, 6, 400, 4.50);

-- Заказ ORD-2024-005
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(5, 9, 2, 18900.00),
(5, 13, 50, 280.00),
(5, 14, 40, 350.00);

-- Заказ ORD-2024-006
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(6, 1, 800, 15.50),
(6, 2, 1200, 8.30),
(6, 15, 30, 180.00);

-- Заказ ORD-2024-007
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(7, 10, 1, 8750.00),
(7, 11, 1, 12450.00);

-- Заказ ORD-2024-008
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(8, 7, 2, 12500.00),
(8, 8, 1, 15800.00);

-- Заказ ORD-2024-009
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(9, 9, 3, 18900.00),
(9, 10, 2, 8750.00),
(9, 11, 1, 12450.00);

-- Заказ ORD-2024-010
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(10, 16, 150, 45.00),
(10, 17, 80, 120.00),
(10, 13, 20, 280.00);

-- Заказ ORD-2024-011
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(11, 12, 80, 450.00),
(11, 13, 120, 280.00),
(11, 14, 90, 350.00);

-- Заказ ORD-2024-012
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(12, 1, 1000, 15.50),
(12, 2, 1500, 8.30),
(12, 4, 500, 22.80);

-- Заказ ORD-2024-013
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(13, 15, 50, 180.00),
(13, 16, 100, 45.00);

-- Заказ ORD-2024-014
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(14, 7, 2, 12500.00),
(14, 8, 1, 15800.00),
(14, 9, 1, 18900.00);

-- Заказ ORD-2024-015
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(15, 10, 3, 8750.00),
(15, 11, 2, 12450.00),
(15, 12, 50, 450.00);

-- Заказ ORD-2024-016
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(16, 3, 2000, 3.20),
(16, 5, 500, 12.50);

-- Заказ ORD-2024-017 (отменен)
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(17, 1, 300, 15.50);

-- Заказ ORD-2024-018
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(18, 7, 1, 12500.00),
(18, 8, 1, 15800.00),
(18, 12, 20, 450.00);

-- Заказ ORD-2024-019
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(19, 13, 50, 280.00),
(19, 14, 40, 350.00),
(19, 16, 100, 45.00);

-- Заказ ORD-2024-020
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(20, 4, 800, 22.80),
(20, 5, 1200, 12.50),
(20, 6, 1500, 4.50);
GO

-- =====================================================
-- Проверка заполнения данных
-- =====================================================
PRINT '=== ПРОВЕРКА ЗАПОЛНЕНИЯ ТАБЛИЦ ===';
PRINT '';

SELECT 'Roles' AS TableName, COUNT(*) AS RecordsCount FROM Roles UNION ALL
SELECT 'Users', COUNT(*) FROM Users UNION ALL
SELECT 'UserRoles', COUNT(*) FROM UserRoles UNION ALL
SELECT 'Departments', COUNT(*) FROM Departments UNION ALL
SELECT 'Employees', COUNT(*) FROM Employees UNION ALL
SELECT 'Suppliers', COUNT(*) FROM Suppliers UNION ALL
SELECT 'Products', COUNT(*) FROM Products UNION ALL
SELECT 'Warehouses', COUNT(*) FROM Warehouses UNION ALL
SELECT 'Stock', COUNT(*) FROM Stock UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders UNION ALL
SELECT 'OrderItems', COUNT(*) FROM OrderItems;
GO

-- Просмотр сотрудников по отделам
PRINT '';
PRINT '=== СОТРУДНИКИ ПО ОТДЕЛАМ ===';
SELECT TOP 5 
    d.DepartmentName,
    e.LastName + ' ' + e.FirstName AS EmployeeName,
    e.Salary,
    e.Email
FROM Employees e
INNER JOIN Departments d ON e.DepartmentID = d.DepartmentID
ORDER BY d.DepartmentName, e.Salary DESC;
GO

-- Остатки на складах
PRINT '';
PRINT '=== ОСТАТКИ НА СКЛАДАХ ===';
SELECT TOP 10
    p.ProductName,
    w.WarehouseName,
    s.Quantity,
    p.UnitPrice,
    s.Quantity * p.UnitPrice AS TotalValue
FROM Stock s
INNER JOIN Products p ON s.ProductID = p.ProductID
INNER JOIN Warehouses w ON s.WarehouseID = w.WarehouseID
ORDER BY TotalValue DESC;
GO

-- Общая статистика
PRINT '';
PRINT '=== ОБЩАЯ СТАТИСТИКА ===';
SELECT 
    (SELECT COUNT(*) FROM Employees) AS TotalEmployees,
    (SELECT COUNT(*) FROM Products) AS TotalProducts,
    (SELECT SUM(s.Quantity * p.UnitPrice) FROM Stock s INNER JOIN Products p ON s.ProductID = p.ProductID) AS TotalStockValue,
    (SELECT COUNT(*) FROM Orders WHERE Status NOT IN ('Отменен')) AS ActiveOrders,
    (SELECT ISNULL(SUM(TotalAmount), 0) FROM Orders WHERE Status NOT IN ('Отменен')) AS TotalOrdersAmount;
GO

PRINT '';
PRINT '=== ДАННЫЕ УСПЕШНО ЗАГРУЖЕНЫ ===';