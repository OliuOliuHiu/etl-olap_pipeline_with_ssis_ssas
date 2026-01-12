-- Retrieve data for Dim_Employee
SELECT 
    e.NationalIDNumber AS ID,
    p.FirstName,
    p.LastName,
    e.JobTitle,
    d.Name AS Department
FROM HumanResources.Employee e
JOIN Person.Person p ON e.BusinessEntityID = p.BusinessEntityID
JOIN HumanResources.EmployeeDepartmentHistory edh ON e.BusinessEntityID = edh.BusinessEntityID
JOIN HumanResources.Department d ON edh.DepartmentID = d.DepartmentID
WHERE edh.EndDate IS NULL; -- Get current department assignment

-- Retrieve data for Dim_Customer
SELECT 
    c.CustomerID,
    p.FirstName,
    p.LastName,
    ph.PhoneNumber AS Phone,
    e.EmailAddress AS Email
FROM Sales.Customer c
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
LEFT JOIN Person.PersonPhone ph ON p.BusinessEntityID = ph.BusinessEntityID
LEFT JOIN Person.EmailAddress e ON p.BusinessEntityID = e.BusinessEntityID
WHERE c.PersonID IS NOT NULL;

-- Retrieve data for Dim_Territory
SELECT 
    TerritoryID,
    Name,
    CountryRegionCode,
    [Group]
FROM Sales.SalesTerritory;

-- Retrieve data for Dim_Shift
SELECT 
    ShiftID,
    Name AS ShiftName,
    StartTime,
    EndTime
FROM AdventureWorks2019.HumanResources.Shift;

-- Retrieve data for Dim_Product
SELECT 
    p.ProductID,
    p.Name AS ProductName,
    ps.Name AS ProductSubcategory
FROM Production.Product p
LEFT JOIN Production.ProductSubcategory ps 
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID;

-- Retrieve data for FactSales
SELECT
    soh.CustomerID AS CustomerKey,
    sod.ProductID AS ProductKey,
    CAST(soh.OrderDate AS DATETIME) AS OrderDate,
    soh.TerritoryID AS TerritoryKey,
    sod.UnitPrice,
    sod.OrderQty AS OrderQuantity,
    (sod.UnitPrice * sod.OrderQty) AS Revenue
FROM Sales.SalesOrderDetail sod
JOIN Sales.SalesOrderHeader soh 
    ON sod.SalesOrderID = soh.SalesOrderID
WHERE soh.Status = 5;  -- Chỉ lấy các đơn hàng đã hoàn thành

-- Retrieve data for FactHumanResource
WITH LatestSalary AS (
    SELECT 
        eph.BusinessEntityID AS EmployeeID,
        eph.Rate AS Salary,
        eph.ModifiedDate,
        ROW_NUMBER() OVER (PARTITION BY eph.BusinessEntityID ORDER BY eph.ModifiedDate DESC) AS RowNum
    FROM HumanResources.EmployeePayHistory eph
)
SELECT 
    e.BusinessEntityID AS EmployeeID,
    ls.Salary,
    ISNULL(sp.TerritoryID, 0) AS TerritoryID,
    edh.ShiftID,
    p.VacationHours,
    p.SickLeaveHours,
    e.HireDate,
    ISNULL(SUM(soh.TotalDue) / NULLIF(COUNT(DISTINCT soh.SalesOrderID), 0), 0) AS RevenuePerPerson
FROM HumanResources.Employee e
-- Join với bảng LatestSalary để lấy Salary có ModifiedDate mới nhất
INNER JOIN LatestSalary ls 
    ON e.BusinessEntityID = ls.EmployeeID AND ls.RowNum = 1
LEFT JOIN Sales.SalesPerson sp 
    ON e.BusinessEntityID = sp.BusinessEntityID
LEFT JOIN Sales.SalesOrderHeader soh 
    ON sp.BusinessEntityID = soh.SalesPersonID
LEFT JOIN HumanResources.EmployeeDepartmentHistory edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
LEFT JOIN HumanResources.Employee p
    ON e.BusinessEntityID = p.BusinessEntityID
GROUP BY 
    e.BusinessEntityID, 
    ls.Salary, 
    sp.TerritoryID, 
    edh.ShiftID, 
    p.VacationHours, 
    p.SickLeaveHours, 
    e.HireDate
ORDER BY e.BusinessEntityID;









