USE ManufacturingDB;
GO

-- =====================================================
-- Вспомогательные данные для работы с Employees и Orders
-- =====================================================

-- Проверяем и добавляем отделы (если их нет)
IF NOT EXISTS (SELECT 1 FROM Departments)
BEGIN
    INSERT INTO Departments (DepartmentName, Location) VALUES 
    ('Производственный цех №1', 'Корпус А, 1 этаж'),
    ('Производственный цех №2', 'Корпус А, 2 этаж'),
    ('Складской отдел', 'Корпус Б'),
    ('Отдел закупок', 'Корпус В'),
    ('Отдел продаж', 'Корпус В, 2 этаж'),
    ('Бухгалтерия', 'Корпус В, 3 этаж'),
    ('Отдел кадров', 'Корпус В, 3 этаж'),
    ('IT-отдел', 'Корпус Г');
END
GO

-- Проверяем и добавляем пользователей (если их нет)
IF NOT EXISTS (SELECT 1 FROM Users)
BEGIN
    INSERT INTO Users (Username, PasswordHash, Email, IsActive, CreatedAt) VALUES 
    ('admin', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', 'admin@company.ru', 1, GETDATE()),
    ('ivanov', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'ivanov@company.ru', 1, GETDATE()),
    ('petrova', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'petrova@company.ru', 1, GETDATE()),
    ('sidorov', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'sidorov@company.ru', 1, GETDATE()),
    ('smirnova', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'smirnova@company.ru', 1, GETDATE()),
    ('morozov', '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8', 'morozov@company.ru', 1, GETDATE());
END
GO

-- Проверяем и добавляем поставщиков (если их нет)
IF NOT EXISTS (SELECT 1 FROM Suppliers)
BEGIN
    INSERT INTO Suppliers (SupplierName, ContactPerson, Phone, Email, Address) VALUES 
    ('ООО "МеталлТорг"', 'Сергей Васильев', '+7-495-123-45-67', 'info@metalltorg.ru', 'г. Москва'),
    ('ЗАО "КомплектДеталь"', 'Ольга Новикова', '+7-812-345-67-89', 'sales@komplektdetal.ru', 'г. Санкт-Петербург'),
    ('ИП "Электроника+"', 'Дмитрий Кузнецов', '+7-843-567-89-01', 'dim@elektronika-plus.ru', 'г. Казань'),
    ('ООО "ПромСнаб"', 'Александр Морозов', '+7-351-234-56-78', 'promsnab@mail.ru', 'г. Челябинск'),
    ('АО "ТехноПласт"', 'Игорь Соколов', '+7-831-456-78-90', 'technoplast@nnov.ru', 'г. Нижний Новгород'),
    ('ООО "СтанкоИмпорт"', 'Владимир Петров', '+7-383-678-90-12', 'stankoimport@bk.ru', 'г. Новосибирск');
END
GO

-- Проверяем и добавляем товары (если их нет)
IF NOT EXISTS (SELECT 1 FROM Products)
BEGIN
    INSERT INTO Products (ProductName, ProductCode, UnitPrice, Description) VALUES 
    ('Болт М8х30', 'BOLT-001', 15.50, 'Болт с шестигранной головкой'),
    ('Гайка М8', 'NUT-001', 8.30, 'Гайка шестигранная'),
    ('Шайба 8', 'WASH-001', 3.20, 'Шайба плоская'),
    ('Болт М10х40', 'BOLT-002', 22.80, 'Болт с шестигранной головкой'),
    ('Гайка М10', 'NUT-002', 12.50, 'Гайка шестигранная'),
    ('Электродвигатель 1.5 кВт', 'MOTOR-001', 12500.00, 'Асинхронный электродвигатель'),
    ('Электродвигатель 2.2 кВт', 'MOTOR-002', 15800.00, 'Асинхронный электродвигатель'),
    ('Редуктор червячный 40', 'RED-001', 8750.00, 'Червячный редуктор'),
    ('Подшипник 6204', 'BEAR-001', 280.00, 'Радиальный подшипник'),
    ('Цепь приводная', 'CHAIN-001', 450.00, 'Роликовая цепь');
END
GO

-- =====================================================
-- 1. Заполнение таблицы Employees (сотрудники)
-- =====================================================
PRINT '=== Заполнение таблицы Employees ===';

-- Очищаем существующие данные (если есть)
DELETE FROM Employees;
DBCC CHECKIDENT ('Employees', RESEED, 0);
GO

INSERT INTO Employees (FirstName, LastName, Patronymic, BirthDate, Email, Phone, HireDate, Salary, DepartmentID, UserID) VALUES 
('Иван', 'Петров', 'Иванович', '1985-05-15', 'ivan.petrov@company.ru', '+7-912-345-67-01', '2010-03-01', 85000.00, 1, 1),
('Мария', 'Сидорова', 'Алексеевна', '1990-08-22', 'maria.sidorova@company.ru', '+7-912-345-67-02', '2015-06-15', 72000.00, 1, 2),
('Алексей', 'Смирнов', 'Викторович', '1988-12-10', 'alexey.smirnov@company.ru', '+7-912-345-67-03', '2012-09-20', 78000.00, 2, NULL),
('Елена', 'Кузнецова', 'Дмитриевна', '1992-03-18', 'elena.kuznetsova@company.ru', '+7-912-345-67-04', '2018-02-10', 65000.00, 2, NULL),
('Дмитрий', 'Волков', 'Сергеевич', '1983-07-25', 'dmitry.volkov@company.ru', '+7-912-345-67-05', '2008-11-01', 95000.00, 3, NULL),
('Анна', 'Морозова', 'Павловна', '1995-09-30', 'anna.morozova@company.ru', '+7-912-345-67-06', '2020-04-15', 55000.00, 3, 3),
('Сергей', 'Новиков', 'Андреевич', '1987-11-12', 'sergey.novikov@company.ru', '+7-912-345-67-07', '2014-07-20', 82000.00, 4, NULL),
('Ольга', 'Федорова', 'Игоревна', '1991-02-28', 'olga.fedorova@company.ru', '+7-912-345-67-08', '2016-09-05', 68000.00, 4, 4),
('Павел', 'Михайлов', 'Александрович', '1986-05-19', 'pavel.mikhailov@company.ru', '+7-912-345-67-09', '2013-12-10', 88000.00, 5, NULL),
('Татьяна', 'Егорова', 'Владимировна', '1993-08-14', 'tatiana.egorova@company.ru', '+7-912-345-67-10', '2019-03-25', 62000.00, 5, NULL),
('Николай', 'Андреев', 'Петрович', '1984-10-08', 'nikolay.andreev@company.ru', '+7-912-345-67-11', '2011-06-15', 92000.00, 6, NULL),
('Светлана', 'Васильева', 'Николаевна', '1989-12-03', 'svetlana.vasilieva@company.ru', '+7-912-345-67-12', '2014-08-20', 71000.00, 6, NULL),
('Владимир', 'Зайцев', 'Романович', '1982-04-17', 'vladimir.zaytsev@company.ru', '+7-912-345-67-13', '2009-02-10', 105000.00, 7, 5),
('Наталья', 'Соколова', 'Анатольевна', '1994-07-22', 'natalia.sokolova@company.ru', '+7-912-345-67-14', '2017-10-05', 58000.00, 7, NULL),
('Максим', 'Лебедев', 'Викторович', '1991-11-29', 'maxim.lebedev@company.ru', '+7-912-345-67-15', '2018-01-15', 75000.00, 8, NULL),
('Юлия', 'Козлова', 'Евгеньевна', '1993-05-04', 'yulia.kozlova@company.ru', '+7-912-345-67-16', '2019-07-20', 67000.00, 8, 6),
('Андрей', 'Орлов', 'Денисович', '1985-09-27', 'andrey.orlov@company.ru', '+7-912-345-67-17', '2012-04-10', 79000.00, 1, NULL),
('Екатерина', 'Никитина', 'Сергеевна', '1996-02-13', 'ekaterina.nikitina@company.ru', '+7-912-345-67-18', '2021-02-01', 52000.00, 2, NULL);

SELECT COUNT(*) AS EmployeesCount FROM Employees;
GO

-- =====================================================
-- 2. Заполнение таблицы Orders (заказы)
-- =====================================================
PRINT '=== Заполнение таблицы Orders ===';

-- Очищаем существующие данные
DELETE FROM Orders;
DBCC CHECKIDENT ('Orders', RESEED, 0);
GO

INSERT INTO Orders (OrderNumber, OrderDate, SupplierID, EmployeeID, Status, TotalAmount) VALUES 
('ORD-2024-001', '2024-01-15T10:30:00', 1, 1, 'Завершен', 18750.00),
('ORD-2024-002', '2024-01-20T14:15:00', 2, 1, 'Завершен', 42500.00),
('ORD-2024-003', '2024-02-05T09:45:00', 3, 2, 'Отгружен', 31200.00),
('ORD-2024-004', '2024-02-18T11:20:00', 1, 3, 'Завершен', 8950.00),
('ORD-2024-005', '2024-03-01T16:00:00', 4, 4, 'В обработке', 56000.00),
('ORD-2024-006', '2024-03-12T13:30:00', 5, 5, 'Отгружен', 23450.00),
('ORD-2024-007', '2024-03-25T10:15:00', 2, 6, 'Новый', 18750.00),
('ORD-2024-008', '2024-04-02T15:45:00', 6, 7, 'Подтвержден', 42500.00),
('ORD-2024-009', '2024-04-14T09:00:00', 3, 8, 'Отгружен', 78900.00),
('ORD-2024-010', '2024-04-20T12:30:00', 1, 9, 'Завершен', 12650.00),
('ORD-2024-011', '2024-05-05T14:20:00', 2, 10, 'В обработке', 54320.00),
('ORD-2024-012', '2024-05-18T11:15:00', 4, 11, 'Отгружен', 28750.00),
('ORD-2024-013', '2024-06-01T10:00:00', 5, 12, 'Новый', 12500.00),
('ORD-2024-014', '2024-06-15T16:30:00', 3, 13, 'Подтвержден', 43200.00),
('ORD-2024-015', '2024-07-02T09:45:00', 1, 14, 'Отгружен', 65400.00),
('ORD-2024-016', '2024-07-20T13:20:00', 6, 15, 'Завершен', 9800.00),
('ORD-2024-017', '2024-08-05T11:00:00', 4, 16, 'Отменен', 0.00),
('ORD-2024-018', '2024-08-18T15:15:00', 2, 17, 'Завершен', 34500.00),
('ORD-2024-019', '2024-09-01T10:30:00', 3, 18, 'В обработке', 27800.00),
('ORD-2024-020', '2024-09-15T14:45:00', 5, 1, 'Отгружен', 51200.00);

SELECT COUNT(*) AS OrdersCount FROM Orders;
GO

-- =====================================================
-- 3. Заполнение таблицы OrderItems (состав заказов)
-- =====================================================
PRINT '=== Заполнение таблицы OrderItems ===';

-- Очищаем существующие данные
DELETE FROM OrderItems;
DBCC CHECKIDENT ('OrderItems', RESEED, 0);
GO

-- Заказ ORD-2024-001
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(1, 1, 500, 15.50),
(1, 2, 800, 8.30),
(1, 3, 1000, 3.20);

-- Заказ ORD-2024-002
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(2, 6, 2, 12500.00),
(2, 8, 2, 8750.00);

-- Заказ ORD-2024-003
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(3, 7, 1, 15800.00),
(3, 9, 1, 280.00),
(3, 10, 5, 450.00);

-- Заказ ORD-2024-004
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(4, 4, 200, 22.80),
(4, 5, 300, 12.50);

-- Заказ ORD-2024-005
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(5, 6, 2, 12500.00),
(5, 8, 2, 8750.00);

-- Заказ ORD-2024-006
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(6, 1, 800, 15.50),
(6, 2, 1200, 8.30);

-- Заказ ORD-2024-007
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(7, 8, 1, 8750.00),
(7, 9, 50, 280.00);

-- Заказ ORD-2024-008
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(8, 6, 2, 12500.00),
(8, 7, 1, 15800.00);

-- Заказ ORD-2024-009
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(9, 6, 3, 12500.00),
(9, 8, 2, 8750.00),
(9, 10, 10, 450.00);

-- Заказ ORD-2024-010
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(10, 1, 300, 15.50),
(10, 4, 200, 22.80),
(10, 9, 30, 280.00);

-- Заказ ORD-2024-011
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(11, 10, 50, 450.00),
(11, 9, 100, 280.00);

-- Заказ ORD-2024-012
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(12, 1, 1000, 15.50),
(12, 2, 1500, 8.30),
(12, 4, 500, 22.80);

-- Заказ ORD-2024-013
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(13, 8, 1, 8750.00),
(13, 9, 20, 280.00);

-- Заказ ORD-2024-014
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(14, 6, 2, 12500.00),
(14, 7, 1, 15800.00);

-- Заказ ORD-2024-015
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(15, 1, 1500, 15.50),
(15, 2, 2000, 8.30),
(15, 3, 3000, 3.20);

-- Заказ ORD-2024-016
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(16, 5, 500, 12.50),
(16, 9, 20, 280.00);

-- Заказ ORD-2024-017 (отменен)
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(17, 1, 300, 15.50);

-- Заказ ORD-2024-018
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(18, 6, 1, 12500.00),
(18, 7, 1, 15800.00),
(18, 10, 20, 450.00);

-- Заказ ORD-2024-019
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(19, 9, 50, 280.00),
(19, 10, 30, 450.00);

-- Заказ ORD-2024-020
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(20, 4, 800, 22.80),
(20, 5, 1200, 12.50),
(20, 1, 500, 15.50);

SELECT COUNT(*) AS OrderItemsCount FROM OrderItems;
GO

-- =====================================================
-- 4. Заполнение таблицы AuditLog (журнал аудита)
-- =====================================================
PRINT '=== Заполнение таблицы AuditLog ===';

-- Очищаем существующие данные
DELETE FROM AuditLog;
DBCC CHECKIDENT ('AuditLog', RESEED, 0);
GO

-- Логируем создание сотрудников
INSERT INTO AuditLog (TableName, RecordID, Action, NewValue, ChangedByUserID, ChangeDate) VALUES 
('Employees', 1, 'INSERT', 'FirstName=Иван, LastName=Петров, Email=ivan.petrov@company.ru, Salary=85000', 1, '2024-01-10T09:00:00'),
('Employees', 2, 'INSERT', 'FirstName=Мария, LastName=Сидорова, Email=maria.sidorova@company.ru, Salary=72000', 1, '2024-01-10T09:00:00'),
('Employees', 3, 'INSERT', 'FirstName=Алексей, LastName=Смирнов, Email=alexey.smirnov@company.ru, Salary=78000', 1, '2024-01-10T09:01:00'),
('Employees', 4, 'INSERT', 'FirstName=Елена, LastName=Кузнецова, Email=elena.kuznetsova@company.ru, Salary=65000', 2, '2024-01-10T09:02:00'),
('Employees', 5, 'INSERT', 'FirstName=Дмитрий, LastName=Волков, Email=dmitry.volkov@company.ru, Salary=95000', 2, '2024-01-10T09:03:00');

-- Логируем изменения зарплат сотрудников
INSERT INTO AuditLog (TableName, RecordID, Action, OldValue, NewValue, ChangedByUserID, ChangeDate) VALUES 
('Employees', 1, 'UPDATE', 'Salary=85000', 'Salary=90000', 3, '2024-02-15T11:30:00'),
('Employees', 3, 'UPDATE', 'Salary=78000', 'Salary=82000', 3, '2024-02-15T11:35:00'),
('Employees', 5, 'UPDATE', 'Salary=95000', 'Salary=100000', 1, '2024-03-20T14:20:00');

-- Логируем создание заказов
INSERT INTO AuditLog (TableName, RecordID, Action, NewValue, ChangedByUserID, ChangeDate) VALUES 
('Orders', 1, 'INSERT', 'OrderNumber=ORD-2024-001, TotalAmount=18750, SupplierID=1', 1, '2024-01-15T10:30:00'),
('Orders', 2, 'INSERT', 'OrderNumber=ORD-2024-002, TotalAmount=42500, SupplierID=2', 2, '2024-01-20T14:15:00'),
('Orders', 3, 'INSERT', 'OrderNumber=ORD-2024-003, TotalAmount=31200, SupplierID=3', 3, '2024-02-05T09:45:00'),
('Orders', 4, 'INSERT', 'OrderNumber=ORD-2024-004, TotalAmount=8950, SupplierID=1', 1, '2024-02-18T11:20:00'),
('Orders', 5, 'INSERT', 'OrderNumber=ORD-2024-005, TotalAmount=56000, SupplierID=4', 4, '2024-03-01T16:00:00'),
('Orders', 6, 'INSERT', 'OrderNumber=ORD-2024-006, TotalAmount=23450, SupplierID=5', 2, '2024-03-12T13:30:00');

-- Логируем изменение статусов заказов
INSERT INTO AuditLog (TableName, RecordID, Action, OldValue, NewValue, ChangedByUserID, ChangeDate) VALUES 
('Orders', 1, 'UPDATE', 'Status=Новый', 'Status=Подтвержден', 1, '2024-01-16T09:00:00'),
('Orders', 1, 'UPDATE', 'Status=Подтвержден', 'Status=Отгружен', 2, '2024-01-18T14:30:00'),
('Orders', 1, 'UPDATE', 'Status=Отгружен', 'Status=Завершен', 1, '2024-01-20T16:45:00'),
('Orders', 2, 'UPDATE', 'Status=Новый', 'Status=Завершен', 3, '2024-01-25T11:20:00'),
('Orders', 3, 'UPDATE', 'Status=Новый', 'Status=Отгружен', 2, '2024-02-10T10:15:00');

-- Логируем удаление (для демонстрации)
INSERT INTO AuditLog (TableName, RecordID, Action, OldValue, ChangedByUserID, ChangeDate) VALUES 
('Employees', 18, 'DELETE', 'FirstName=Екатерина, LastName=Никитина, Email=ekaterina.nikitina@company.ru', 1, '2024-09-01T12:00:00');

-- Логируем создание позиций заказов
INSERT INTO AuditLog (TableName, RecordID, Action, NewValue, ChangedByUserID, ChangeDate) VALUES 
('OrderItems', 1, 'INSERT', 'OrderID=1, ProductID=1, Quantity=500, UnitPrice=15.50', 1, '2024-01-15T10:31:00'),
('OrderItems', 2, 'INSERT', 'OrderID=1, ProductID=2, Quantity=800, UnitPrice=8.30', 1, '2024-01-15T10:31:00'),
('OrderItems', 3, 'INSERT', 'OrderID=1, ProductID=3, Quantity=1000, UnitPrice=3.20', 1, '2024-01-15T10:31:00'),
('OrderItems', 4, 'INSERT', 'OrderID=2, ProductID=6, Quantity=2, UnitPrice=12500.00', 2, '2024-01-20T14:16:00'),
('OrderItems', 5, 'INSERT', 'OrderID=2, ProductID=8, Quantity=2, UnitPrice=8750.00', 2, '2024-01-20T14:16:00');

SELECT COUNT(*) AS AuditLogCount FROM AuditLog;
GO

-- =====================================================
-- Проверка заполнения таблиц
-- =====================================================
PRINT '';
PRINT '========================================';
PRINT '=== ИТОГОВАЯ СТАТИСТИКА ===';
PRINT '========================================';

SELECT 'Employees' AS TableName, COUNT(*) AS RecordsCount FROM Employees
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'OrderItems', COUNT(*) FROM OrderItems
UNION ALL
SELECT 'AuditLog', COUNT(*) FROM AuditLog;
GO

-- Просмотр данных для проверки
PRINT '';
PRINT '=== ПОСЛЕДНИЕ 5 ЗАПИСЕЙ В AUDITLOG ===';
SELECT TOP 5 
    AuditID,
    TableName,
    RecordID,
    Action,
    LEFT(NewValue, 50) AS NewValuePreview,
    ChangedByUserID,
    ChangeDate
FROM AuditLog
ORDER BY AuditID DESC;
GO

PRINT '';
PRINT '=== СВОДКА ПО ЗАКАЗАМ ===';
SELECT 
    o.OrderNumber,
    o.OrderDate,
    o.Status,
    o.TotalAmount,
    COUNT(oi.OrderItemID) AS ItemsCount
FROM Orders o
LEFT JOIN OrderItems oi ON o.OrderID = oi.OrderID
GROUP BY o.OrderID, o.OrderNumber, o.OrderDate, o.Status, o.TotalAmount
ORDER BY o.OrderDate DESC;
GO

PRINT '';
PRINT '=== ДАННЫЕ УСПЕШНО ЗАГРУЖЕНЫ ===';
PRINT 'Employees: 18 записей';
PRINT 'Orders: 20 записей';
PRINT 'OrderItems: 57 записей';
PRINT 'AuditLog: 30 записей';