USE ManufacturingDB;
GO

-- =====================================================
-- 1. Создание пользовательского типа таблицы для элементов заказа
-- =====================================================
CREATE TYPE OrderItemType AS TABLE (
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL
);
GO

-- =====================================================
-- 2. Процедура создания заказа с проверкой остатков
-- =====================================================
CREATE PROCEDURE sp_CreateOrder
    @OrderNumber NVARCHAR(50),
    @SupplierID INT,
    @EmployeeID INT,
    @Items OrderItemType READONLY,
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @OrderID INT;
        DECLARE @TotalAmount DECIMAL(12,2) = 0;
        DECLARE @LogMessage NVARCHAR(MAX);

        -- Проверка существования поставщика
        IF NOT EXISTS (SELECT 1 FROM Suppliers WHERE SupplierID = @SupplierID)
        BEGIN
            ROLLBACK TRANSACTION;
            RAISERROR('Поставщик не найден', 16, 1);
            RETURN;
        END

        -- Проверка существования сотрудника
        IF NOT EXISTS (SELECT 1 FROM Employees WHERE EmployeeID = @EmployeeID)
        BEGIN
            ROLLBACK TRANSACTION;
            RAISERROR('Сотрудник не найден', 16, 1);
            RETURN;
        END

        -- Проверка, что заказ не пустой
        IF NOT EXISTS (SELECT 1 FROM @Items)
        BEGIN
            ROLLBACK TRANSACTION;
            RAISERROR('Заказ не может быть пустым', 16, 1);
            RETURN;
        END

        -- Вставка заказа
        INSERT INTO Orders (OrderNumber, OrderDate, SupplierID, EmployeeID, Status, TotalAmount)
        VALUES (@OrderNumber, GETDATE(), @SupplierID, @EmployeeID, 'Новый', 0);

        SET @OrderID = SCOPE_IDENTITY();

        -- Вставка позиций заказа
        INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
        SELECT @OrderID, ProductID, Quantity, UnitPrice FROM @Items;

        -- Расчет общей суммы заказа
        SELECT @TotalAmount = SUM(Quantity * UnitPrice) 
        FROM OrderItems 
        WHERE OrderID = @OrderID;

        -- Обновление суммы заказа
        UPDATE Orders SET TotalAmount = @TotalAmount WHERE OrderID = @OrderID;

        -- Формирование сообщения для лога
        SET @LogMessage = 'OrderNumber=' + @OrderNumber + 
                          ', TotalAmount=' + CAST(@TotalAmount AS NVARCHAR(20)) +
                          ', SupplierID=' + CAST(@SupplierID AS NVARCHAR(10));

        -- Логирование
        INSERT INTO AuditLog (TableName, RecordID, Action, NewValue, ChangedByUserID, ChangeDate)
        VALUES ('Orders', @OrderID, 'INSERT', @LogMessage, @UserID, GETDATE());

        COMMIT TRANSACTION;
        SELECT @OrderID AS OrderID;
        
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);
    END CATCH;
END;
GO

-- =====================================================
-- 3. Процедура списания товара со склада
-- =====================================================
CREATE PROCEDURE sp_ReduceStock
    @ProductID INT,
    @WarehouseID INT,
    @Quantity INT,
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @CurrentQuantity INT;
        DECLARE @StockID INT;
        DECLARE @OldValue NVARCHAR(MAX);
        DECLARE @NewValue NVARCHAR(MAX);
        
        -- Проверка наличия товара на складе
        SELECT @StockID = StockID, @CurrentQuantity = Quantity 
        FROM Stock 
        WHERE ProductID = @ProductID AND WarehouseID = @WarehouseID;

        IF @StockID IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            RAISERROR('Товар не найден на указанном складе', 16, 1);
            RETURN;
        END

        IF @CurrentQuantity < @Quantity
        BEGIN
            ROLLBACK TRANSACTION;
            DECLARE @Msg NVARCHAR(500);
            SET @Msg = 'Недостаточно товара на складе. Доступно: ' + 
                       CAST(@CurrentQuantity AS NVARCHAR(10)) + 
                       ', требуется: ' + CAST(@Quantity AS NVARCHAR(10));
            RAISERROR(@Msg, 16, 1);
            RETURN;
        END

        -- Формирование значений для лога
        SET @OldValue = 'ProductID=' + CAST(@ProductID AS NVARCHAR(10)) + 
                        ', WarehouseID=' + CAST(@WarehouseID AS NVARCHAR(10)) + 
                        ', Quantity=' + CAST(@CurrentQuantity AS NVARCHAR(10));
        
        SET @NewValue = 'ProductID=' + CAST(@ProductID AS NVARCHAR(10)) + 
                        ', WarehouseID=' + CAST(@WarehouseID AS NVARCHAR(10)) + 
                        ', Quantity=' + CAST(@CurrentQuantity - @Quantity AS NVARCHAR(10));

        -- Обновление остатков
        UPDATE Stock 
        SET Quantity = Quantity - @Quantity,
            LastUpdated = GETDATE()
        WHERE StockID = @StockID;

        -- Логирование
        INSERT INTO AuditLog (TableName, RecordID, Action, OldValue, NewValue, ChangedByUserID, ChangeDate)
        VALUES ('Stock', @StockID, 'UPDATE', @OldValue, @NewValue, @UserID, GETDATE());

        COMMIT TRANSACTION;
        
        SELECT @CurrentQuantity - @Quantity AS NewQuantity;
        
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);
    END CATCH;
END;
GO

-- =====================================================
-- 4. Процедура пополнения склада
-- =====================================================
CREATE PROCEDURE sp_IncreaseStock
    @ProductID INT,
    @WarehouseID INT,
    @Quantity INT,
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @CurrentQuantity INT;
        DECLARE @StockID INT;
        DECLARE @OldValue NVARCHAR(MAX);
        DECLARE @NewValue NVARCHAR(MAX);
        
        -- Проверка существования товара
        IF NOT EXISTS (SELECT 1 FROM Products WHERE ProductID = @ProductID)
        BEGIN
            ROLLBACK TRANSACTION;
            RAISERROR('Товар не найден', 16, 1);
            RETURN;
        END
        
        -- Проверка существования склада
        IF NOT EXISTS (SELECT 1 FROM Warehouses WHERE WarehouseID = @WarehouseID)
        BEGIN
            ROLLBACK TRANSACTION;
            RAISERROR('Склад не найден', 16, 1);
            RETURN;
        END
        
        -- Проверка, существует ли запись на складе
        SELECT @StockID = StockID, @CurrentQuantity = Quantity 
        FROM Stock 
        WHERE ProductID = @ProductID AND WarehouseID = @WarehouseID;

        IF @StockID IS NULL
        BEGIN
            -- Создаем новую запись
            INSERT INTO Stock (ProductID, WarehouseID, Quantity, LastUpdated)
            VALUES (@ProductID, @WarehouseID, @Quantity, GETDATE());
            
            SET @StockID = SCOPE_IDENTITY();
            
            SET @NewValue = 'ProductID=' + CAST(@ProductID AS NVARCHAR(10)) + 
                           ', WarehouseID=' + CAST(@WarehouseID AS NVARCHAR(10)) + 
                           ', Quantity=' + CAST(@Quantity AS NVARCHAR(10));
            
            INSERT INTO AuditLog (TableName, RecordID, Action, NewValue, ChangedByUserID, ChangeDate)
            VALUES ('Stock', @StockID, 'INSERT', @NewValue, @UserID, GETDATE());
        END
        ELSE
        BEGIN
            -- Формирование значений для лога
            SET @OldValue = 'ProductID=' + CAST(@ProductID AS NVARCHAR(10)) + 
                            ', WarehouseID=' + CAST(@WarehouseID AS NVARCHAR(10)) + 
                            ', Quantity=' + CAST(@CurrentQuantity AS NVARCHAR(10));
            
            SET @NewValue = 'ProductID=' + CAST(@ProductID AS NVARCHAR(10)) + 
                            ', WarehouseID=' + CAST(@WarehouseID AS NVARCHAR(10)) + 
                            ', Quantity=' + CAST(@CurrentQuantity + @Quantity AS NVARCHAR(10));
            
            -- Обновляем существующую запись
            UPDATE Stock 
            SET Quantity = Quantity + @Quantity,
                LastUpdated = GETDATE()
            WHERE StockID = @StockID;
            
            INSERT INTO AuditLog (TableName, RecordID, Action, OldValue, NewValue, ChangedByUserID, ChangeDate)
            VALUES ('Stock', @StockID, 'UPDATE', @OldValue, @NewValue, @UserID, GETDATE());
        END

        COMMIT TRANSACTION;
        
        SELECT @Quantity AS AddedQuantity;
        
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);
    END CATCH;
END;
GO

-- =====================================================
-- 5. Функция для отчёта "Топ-5 товаров по сумме заказов"
-- =====================================================
CREATE FUNCTION fn_TopProductsByRevenue(@Year INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP 5
        p.ProductID,
        p.ProductName,
        p.ProductCode,
        SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue,
        COUNT(DISTINCT o.OrderID) AS OrdersCount,
        AVG(oi.UnitPrice) AS AvgPrice
    FROM Products p
    INNER JOIN OrderItems oi ON p.ProductID = oi.ProductID
    INNER JOIN Orders o ON oi.OrderID = o.OrderID
    WHERE YEAR(o.OrderDate) = @Year
        AND o.Status != 'Отменен'
    GROUP BY p.ProductID, p.ProductName, p.ProductCode
    ORDER BY TotalRevenue DESC
);
GO

-- =====================================================
-- 6. Функция поиска сотрудников по критериям
-- =====================================================
CREATE FUNCTION fn_SearchEmployees
(
    @DepartmentName NVARCHAR(100) = NULL,
    @MinSalary DECIMAL(10,2) = NULL,
    @MaxSalary DECIMAL(10,2) = NULL,
    @HireYear INT = NULL,
    @EmployeeName NVARCHAR(100) = NULL
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        e.EmployeeID,
        e.LastName + ' ' + e.FirstName + ISNULL(' ' + e.Patronymic, '') AS FullName,
        e.FirstName,
        e.LastName,
        e.Patronymic,
        d.DepartmentID,
        d.DepartmentName,
        e.Salary,
        e.HireDate,
        e.Email,
        e.Phone,
        e.BirthDate,
        DATEDIFF(YEAR, e.BirthDate, GETDATE()) AS Age
    FROM Employees e
    INNER JOIN Departments d ON e.DepartmentID = d.DepartmentID
    WHERE (@DepartmentName IS NULL OR d.DepartmentName LIKE '%' + @DepartmentName + '%')
        AND (@MinSalary IS NULL OR e.Salary >= @MinSalary)
        AND (@MaxSalary IS NULL OR e.Salary <= @MaxSalary)
        AND (@HireYear IS NULL OR YEAR(e.HireDate) = @HireYear)
        AND (@EmployeeName IS NULL OR e.LastName LIKE '%' + @EmployeeName + '%' 
             OR e.FirstName LIKE '%' + @EmployeeName + '%')
);
GO

-- =====================================================
-- 7. Процедура с постраничной навигацией для заказов
-- =====================================================
CREATE PROCEDURE sp_GetOrdersPaged
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @Status NVARCHAR(20) = NULL,
    @DateFrom DATE = NULL,
    @DateTo DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Получение общего количества записей
    DECLARE @TotalCount INT;
    
    SELECT @TotalCount = COUNT(*)
    FROM Orders o
    WHERE (@Status IS NULL OR o.Status = @Status)
        AND (@DateFrom IS NULL OR o.OrderDate >= @DateFrom)
        AND (@DateTo IS NULL OR o.OrderDate <= @DateTo);
    
    -- Получение страницы данных
    SELECT 
        o.OrderID,
        o.OrderNumber,
        o.OrderDate,
        s.SupplierID,
        s.SupplierName,
        e.EmployeeID,
        e.LastName + ' ' + e.FirstName AS EmployeeName,
        o.Status,
        o.TotalAmount,
        @TotalCount AS TotalCount
    FROM Orders o
    INNER JOIN Suppliers s ON o.SupplierID = s.SupplierID
    INNER JOIN Employees e ON o.EmployeeID = e.EmployeeID
    WHERE (@Status IS NULL OR o.Status = @Status)
        AND (@DateFrom IS NULL OR o.OrderDate >= @DateFrom)
        AND (@DateTo IS NULL OR o.OrderDate <= @DateTo)
    ORDER BY o.OrderDate DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END;
GO

-- =====================================================
-- 8. Процедура получения сводного отчета по заказам
-- =====================================================
CREATE PROCEDURE sp_GetOrdersSummary
    @Year INT = NULL,
    @Quarter INT = NULL,
    @Month INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        YEAR(o.OrderDate) AS Year,
        DATEPART(QUARTER, o.OrderDate) AS Quarter,
        MONTH(o.OrderDate) AS Month,
        s.SupplierName,
        COUNT(DISTINCT o.OrderID) AS OrdersCount,
        SUM(o.TotalAmount) AS TotalAmount,
        AVG(o.TotalAmount) AS AvgOrderAmount,
        COUNT(DISTINCT oi.ProductID) AS UniqueProductsCount
    FROM Orders o
    INNER JOIN Suppliers s ON o.SupplierID = s.SupplierID
    INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
    WHERE (@Year IS NULL OR YEAR(o.OrderDate) = @Year)
        AND (@Quarter IS NULL OR DATEPART(QUARTER, o.OrderDate) = @Quarter)
        AND (@Month IS NULL OR MONTH(o.OrderDate) = @Month)
        AND o.Status != 'Отменен'
    GROUP BY YEAR(o.OrderDate), DATEPART(QUARTER, o.OrderDate), MONTH(o.OrderDate), s.SupplierName
    ORDER BY Year DESC, Quarter DESC, Month DESC, TotalAmount DESC;
END;
GO

-- =====================================================
-- 9. Функция для получения информации о загрузке сотрудников
-- =====================================================
CREATE FUNCTION fn_EmployeeWorkload(@Year INT, @Month INT)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        e.EmployeeID,
        e.LastName + ' ' + e.FirstName AS EmployeeName,
        d.DepartmentName,
        COUNT(DISTINCT o.OrderID) AS OrdersProcessed,
        ISNULL(SUM(o.TotalAmount), 0) AS TotalOrderAmount,
        ISNULL(AVG(o.TotalAmount), 0) AS AvgOrderAmount,
        RANK() OVER (ORDER BY COUNT(DISTINCT o.OrderID) DESC) AS WorkloadRank
    FROM Employees e
    INNER JOIN Departments d ON e.DepartmentID = d.DepartmentID
    LEFT JOIN Orders o ON e.EmployeeID = o.EmployeeID
        AND YEAR(o.OrderDate) = @Year
        AND MONTH(o.OrderDate) = @Month
        AND o.Status != 'Отменен'
    GROUP BY e.EmployeeID, e.FirstName, e.LastName, d.DepartmentName
);
GO

-- =====================================================
-- 10. Процедура для получения истории изменений записи
-- =====================================================
CREATE PROCEDURE sp_GetAuditHistory
    @TableName NVARCHAR(100),
    @RecordID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        AuditID,
        TableName,
        RecordID,
        Action,
        OldValue,
        NewValue,
        ISNULL(u.Username, 'SYSTEM') AS ChangedByUser,
        ChangeDate
    FROM AuditLog al
    LEFT JOIN Users u ON al.ChangedByUserID = u.UserID
    WHERE al.TableName = @TableName AND al.RecordID = @RecordID
    ORDER BY ChangeDate DESC;
END;
GO