USE [SALES_HR]

GO
SELECT dp.name AS [User/Role],
       dp.type_desc AS [Type],
       o.name AS [Object_Name],
       p.permission_name AS [Permission],
       p.state_desc AS [State]
FROM sys.database_permissions p
LEFT JOIN sys.database_principals dp ON p.grantee_principal_id = dp.principal_id
LEFT JOIN sys.objects o ON p.major_id = o.object_id
ORDER BY dp.name, o.name;

-- Tự động xóa tất cả thành viên khỏi vai trò và xóa vai trò
DECLARE @roleName NVARCHAR(128) = 'RegionalManager'; -- Thay bằng tên vai trò bạn muốn xóa
DECLARE @memberName NVARCHAR(128);

-- Lấy danh sách thành viên trong vai trò
DECLARE memberCursor CURSOR FOR
SELECT dp2.name
FROM sys.database_role_members drm
JOIN sys.database_principals dp1 ON drm.role_principal_id = dp1.principal_id
JOIN sys.database_principals dp2 ON drm.member_principal_id = dp2.principal_id
WHERE dp1.name = @roleName;

OPEN memberCursor;
FETCH NEXT FROM memberCursor INTO @memberName;

-- Xóa từng thành viên khỏi vai trò
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC sp_droprolemember @roleName, @memberName;
    FETCH NEXT FROM memberCursor INTO @memberName;
END;

CLOSE memberCursor;
DEALLOCATE memberCursor;

-- Xóa vai trò sau khi tất cả thành viên đã bị loại bỏ
EXEC ('DROP ROLE [' + @roleName + ']');


-- Tạo Role
CREATE ROLE SalesManager;
CREATE ROLE HRManager;
CREATE ROLE DataAnalyst;
CREATE ROLE DataEngineer;


-- Phân quyền cho SalesManager
GRANT SELECT, INSERT ON dbo.FactSales TO SalesManager;
GRANT SELECT ON dbo.Dim_Product TO SalesManager;
GRANT SELECT, UPDATE ON dbo.Dim_Customer TO SalesManager;
GRANT SELECT ON dbo.Dim_Territory TO SalesManager;
GRANT SELECT ON dbo.Dim_Time TO SalesManager;

-- Phân quyền cho HRManager
GRANT SELECT, INSERT, UPDATE ON dbo.FactHumanResource TO HRManager;
GRANT SELECT, UPDATE ON dbo.Dim_Employee TO HRManager;
GRANT SELECT, UPDATE ON dbo.Dim_Shift TO HRManager;
GRANT SELECT, INSERT ON dbo.Dim_Training TO HRManager;

-- Phân quyền cho DataAnalyst
GRANT SELECT ON dbo.FactSales TO DataAnalyst;
GRANT SELECT ON dbo.Dim_Product TO DataAnalyst;
GRANT SELECT ON dbo.Dim_Territory TO DataAnalyst;
GRANT SELECT ON dbo.Dim_Time TO DataAnalyst;

-- Phân quyền cho DataEngineer
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.FactSales TO DataEngineer;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Dim_Product TO DataEngineer;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Dim_Customer TO DataEngineer;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Dim_Territory TO DataEngineer;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Dim_Time TO DataEngineer;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.FactHumanResource TO DataEngineer;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Dim_Employee TO DataEngineer;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Dim_Shift TO DataEngineer;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.Dim_Training TO DataEngineer;

-- Tạo login cho SalesManager
CREATE LOGIN User_Sales WITH PASSWORD = 'StrongPassword123!';

-- Tạo login cho HRManager
CREATE LOGIN User_HR WITH PASSWORD = 'StrongPassword123!';

-- Tạo login cho DataAnalyst
CREATE LOGIN User_DA WITH PASSWORD = 'StrongPassword123!';

-- Tạo login cho DataEngineer
CREATE LOGIN User_DE WITH PASSWORD = 'StrongPassword123!';

-- Sử dụng database mục tiêu trước khi tạo user
USE [SALES_HR] ;

-- Tạo user trong database
CREATE USER User_Sales FOR LOGIN User_Sales;
CREATE USER User_HR FOR LOGIN User_HR;
CREATE USER User_DA FOR LOGIN User_DA;
CREATE USER User_DE FOR LOGIN User_DE;

-- Gán từng user vào role tương ứng
EXEC sp_addrolemember 'SalesManager', 'User_Sales';
EXEC sp_addrolemember 'HRManager', 'User_HR';
EXEC sp_addrolemember 'DataAnalyst', 'User_DA';
EXEC sp_addrolemember 'DataEngineer', 'User_DE';


SELECT 
    dp.name AS RoleName,                 -- Tên Role
    mp.name AS MemberName,              -- Tên User được gán Role
    o.name AS TableName,                -- Tên bảng hoặc đối tượng
    STRING_AGG(p.permission_name, ', ') AS Permissions -- Gộp tất cả quyền vào một ô
FROM 
    sys.database_role_members rm
JOIN 
    sys.database_principals dp ON rm.role_principal_id = dp.principal_id
JOIN 
    sys.database_principals mp ON rm.member_principal_id = mp.principal_id
JOIN 
    sys.database_permissions p ON dp.principal_id = p.grantee_principal_id
JOIN 
    sys.objects o ON p.major_id = o.object_id
WHERE 
    o.type IN ('U')                      -- Chỉ lấy các đối tượng là bảng (User Table)
GROUP BY 
    dp.name, mp.name, o.name
ORDER BY 
    RoleName, TableName;

