USE ManufacturingDB;
GO

-- =====================================================
-- Триггер для автоматического аудита изменений в Employees
-- =====================================================
CREATE TRIGGER trg_Employees_Audit
ON Employees
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @UserID INT;
    DECLARE @OldValue NVARCHAR(MAX);
    DECLARE @NewValue NVARCHAR(MAX);
    
    -- Получение ID пользователя из контекста сессии
    SET @UserID = CAST(SESSION_CONTEXT(N'UserID') AS INT);
    IF @UserID IS NULL
        SET @UserID = 1;
    
    -- Логирование INSERT
    IF EXISTS (SELECT * FROM inserted) AND NOT EXISTS (SELECT * FROM deleted)
    BEGIN
        INSERT INTO AuditLog (TableName, RecordID, Action, NewValue, ChangedByUserID, ChangeDate)
        SELECT 
            'Employees',
            i.EmployeeID,
            'INSERT',
            'FirstName=' + ISNULL(i.FirstName, 'NULL') + 
            ', LastName=' + ISNULL(i.LastName, 'NULL') + 
            ', Email=' + ISNULL(i.Email, 'NULL') + 
            ', Salary=' + CAST(ISNULL(i.Salary, 0) AS NVARCHAR(20)),
            @UserID,
            GETDATE()
        FROM inserted i;
    END
    
    -- Логирование UPDATE
    IF EXISTS (SELECT * FROM inserted) AND EXISTS (SELECT * FROM deleted)
    BEGIN
        INSERT INTO AuditLog (TableName, RecordID, Action, OldValue, NewValue, ChangedByUserID, ChangeDate)
        SELECT 
            'Employees',
            i.EmployeeID,
            'UPDATE',
            'FirstName=' + ISNULL(d.FirstName, 'NULL') + 
            ', LastName=' + ISNULL(d.LastName, 'NULL') + 
            ', Email=' + ISNULL(d.Email, 'NULL') + 
            ', Salary=' + CAST(ISNULL(d.Salary, 0) AS NVARCHAR(20)),
            'FirstName=' + ISNULL(i.FirstName, 'NULL') + 
            ', LastName=' + ISNULL(i.LastName, 'NULL') + 
            ', Email=' + ISNULL(i.Email, 'NULL') + 
            ', Salary=' + CAST(ISNULL(i.Salary, 0) AS NVARCHAR(20)),
            @UserID,
            GETDATE()
        FROM inserted i
        INNER JOIN deleted d ON i.EmployeeID = d.EmployeeID;
    END
    
    -- Логирование DELETE
    IF EXISTS (SELECT * FROM deleted) AND NOT EXISTS (SELECT * FROM inserted)
    BEGIN
        INSERT INTO AuditLog (TableName, RecordID, Action, OldValue, ChangedByUserID, ChangeDate)
        SELECT 
            'Employees',
            d.EmployeeID,
            'DELETE',
            'FirstName=' + ISNULL(d.FirstName, 'NULL') + 
            ', LastName=' + ISNULL(d.LastName, 'NULL') + 
            ', Email=' + ISNULL(d.Email, 'NULL') + 
            ', Salary=' + CAST(ISNULL(d.Salary, 0) AS NVARCHAR(20)),
            @UserID,
            GETDATE()
        FROM deleted d;
    END
END;
GO