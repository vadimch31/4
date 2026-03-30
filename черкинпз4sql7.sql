-- =====================================================
-- Информация о структуре базы данных для диаграммы
-- =====================================================

USE ManufacturingDB;
GO

-- Вывод информации о всех таблицах и их столбцах
SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE,
    COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO

-- Вывод информации о первичных ключах
SELECT 
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME AS PK_NAME,
    c.COLUMN_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
INNER JOIN INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE ccu 
    ON tc.CONSTRAINT_NAME = ccu.CONSTRAINT_NAME
INNER JOIN INFORMATION_SCHEMA.COLUMNS c 
    ON ccu.TABLE_NAME = c.TABLE_NAME 
    AND ccu.COLUMN_NAME = c.COLUMN_NAME
WHERE tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
    AND tc.TABLE_SCHEMA = 'dbo'
ORDER BY tc.TABLE_NAME;
GO

-- Вывод информации о внешних ключах (связях)
SELECT 
    fk.name AS FK_Name,
    OBJECT_NAME(fk.parent_object_id) AS Table_Name,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS Column_Name,
    OBJECT_NAME(fk.referenced_object_id) AS Ref_Table_Name,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS Ref_Column_Name,
    fk.delete_referential_action_desc AS Delete_Rule,
    fk.update_referential_action_desc AS Update_Rule
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc 
    ON fk.object_id = fkc.constraint_object_id
WHERE OBJECT_NAME(fk.parent_object_id) IN (
    'Roles', 'Users', 'UserRoles', 'Departments', 'Employees', 
    'Suppliers', 'Products', 'Warehouses', 'Stock', 'Orders', 
    'OrderItems', 'AuditLog'
)
ORDER BY Table_Name, FK_Name;
GO