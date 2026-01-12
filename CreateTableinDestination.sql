CREATE TABLE Dim_Employee (
    EmployeeKey INT identity(1,1) PRIMARY KEY,
    EmployeeID NVARCHAR(15),
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    PersonType NCHAR(2),
    Title NVARCHAR(8),
    Department NVARCHAR(50),
    StartDate DATETIME,
    EndDate DATETIME,
    IsDeleted BIT
);

CREATE TABLE Dim_Training (
    TrainingKey INT identity(1,1) PRIMARY KEY,
    TrainingID INT,
    TrainingProgramName NVARCHAR(100),
    TrainingType NVARCHAR(50),
    TrainingOutcome NVARCHAR(50),
    Trainer NVARCHAR(50),
    StartDate DATETIME,
    EndDate DATETIME,
    IsDeleted BIT
);

CREATE TABLE Dim_Territory (
    TerritoryKey INT identity(1,1) PRIMARY KEY,
    TerritoryID INT,
    Name NVARCHAR(50),
    CountryRegionCode NVARCHAR(3),
    [Group] NVARCHAR(50),
    StartDate DATETIME,
    EndDate DATETIME,
    IsDeleted BIT
);
CREATE TABLE Dim_Customer (
    CustomerKey INT identity(1,1) PRIMARY KEY,
    CustomerID INT,
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Phone NVARCHAR(20),
    Email NVARCHAR(100),
    StartDate DATETIME,
    EndDate DATETIME,
    IsDeleted BIT
);


CREATE TABLE Dim_Product (
    ProductKey INT identity(1,1) PRIMARY KEY,
    ProductID INT,
    ProductName NVARCHAR(50),
    ProductSubcategory NVARCHAR(50),
    StartDate DATETIME,
    EndDate DATETIME,
    IsDeleted BIT
);
-- Xóa bảng DimDate nếu đã tồn tại
DROP TABLE IF EXISTS DimDate;

-- Khai báo biến
DECLARE @StartDate DATE = '20040101';
DECLARE @Year INT = 14;
DECLARE @CutoffDate DATE = DATEADD(DAY, -1, DATEADD(YEAR, @Year, @StartDate));

-- Tạo dữ liệu ngày tháng sử dụng CTE
;WITH seq(n) AS 
(
    SELECT 0 UNION ALL 
    SELECT n + 1 FROM seq
    WHERE n < DATEDIFF(DAY, @StartDate, @CutoffDate)
),
d(d) AS 
(
    SELECT DATEADD(DAY, n, @StartDate) FROM seq
),
src AS
(
    SELECT
        DateKey         	= CONVERT(DATETIME, d),
        TheDay         		= DATEPART(DAY, d),
        TheDayName      	= DATENAME(WEEKDAY, d),
        TheWeek         	= DATEPART(WEEK, d),
        TheISOWeek      	= DATEPART(ISO_WEEK, d),
        TheDayOfWeek    	= DATEPART(WEEKDAY, d),
        TheMonth        	= DATEPART(MONTH, d),
        TheMonthName    	= DATENAME(MONTH, d),
        TheQuarter      	= DATEPART(QUARTER, d),
        TheYear         	= DATEPART(YEAR, d),
        TheFirstOfMonth 	= DATEFROMPARTS(YEAR(d), MONTH(d), 1),
        TheLastOfYear   	= DATEFROMPARTS(YEAR(d), 12, 31),
        TheDayOfYear    	= DATEPART(DAYOFYEAR, d)
    FROM d
)

-- Tạo bảng DimDate và sao chép dữ liệu từ CTE src vào đó
SELECT * 
INTO Dim_Time
FROM src
ORDER BY DateKey
OPTION (MAXRECURSION 0);

-- Tạo bảng Dim_Shift
CREATE TABLE Dim_Shift (
    ShiftKey INT PRIMARY KEY IDENTITY(1,1), -- Khóa chính tự tăng
    ShiftID INT,
    ShiftName NVARCHAR(50),
    StartDate DATETIME,
    EndDate DATETIME,
    IsDeleted BIT,
);


CREATE TABLE FactHumanResource (
    HRKey INT IDENTITY(1,1) PRIMARY KEY,
    TrainingHours DECIMAL(10, 2),
    RevenuePerPerson DECIMAL(10, 2),
    Salary DECIMAL(15, 2),
    EmployeeKey INT,
    DateKey DATETIME,
    TrainingID INT,
    TrainingCost DECIMAL(15, 2),
    TerritoryKey INT,
    FOREIGN KEY (EmployeeKey) REFERENCES Dim_Employee(EmployeeKey),
    FOREIGN KEY (DateKey) REFERENCES DimDate(DateKey),
    FOREIGN KEY (TrainingID) REFERENCES Dim_Training(TrainingKey),
    FOREIGN KEY (TerritoryKey) REFERENCES Dim_Territory(TerritoryKey)
);


CREATE TABLE FactSales (
    FactKey INT IDENTITY(1,1) PRIMARY KEY,
    UnitPrice DECIMAL(10, 2),
    OrderQuantity INT,
    Revenue DECIMAL(15, 2),
    EmployeeKey INT,
    DateKey DATETIME,
    CustomerID INT,
    ProductID INT,
    TerritoryKey INT,
    FOREIGN KEY (EmployeeKey) REFERENCES Dim_Employee(EmployeeKey),
    FOREIGN KEY (DateKey) REFERENCES DimDate(DateKey),
    FOREIGN KEY (CustomerID) REFERENCES Dim_Customer(CustomerKey),
    FOREIGN KEY (ProductID) REFERENCES Dim_Product(ProductKey),
    FOREIGN KEY (TerritoryKey) REFERENCES Dim_Territory(TerritoryKey)
);

CREATE TABLE Audit_Log (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    PackageName nVARCHAR(100),      -- Tên package (mỗi bảng là 1 package)       
    OperationType NVARCHAR(20),     -- 'INSERT', 'UPDATE', 'DELETE', 'LOAD'
    StartTime DATETIME,             -- Thời gian bắt đầu
    EndTime DATETIME,               -- Thời gian kết thúc
    Status NVARCHAR(20),            -- 'SUCCESS' hoặc 'FAILURE'
    RecordCount INT,                -- Số bản ghi đã xử lý
    ErrorMessage NVARCHAR(200),     -- Thông báo lỗi (nếu có)
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Thêm khóa ngoại cho TrainingKey (liên kết với Dim_Training)
ALTER TABLE FactHumanResource
ADD CONSTRAINT FK_FactHumanResource_Dim_Training
FOREIGN KEY (TrainingKey) REFERENCES Dim_Training(TrainingKey);


-- Thêm khóa ngoại cho HireDate (liên kết với Dim_Time)
ALTER TABLE FactHumanResource
ADD CONSTRAINT FK_FactHumanResource_Dim_Time
FOREIGN KEY (HireDate) REFERENCES Dim_Time(DateKey);

-- Thêm khóa ngoại cho ShiftKey (liên kết với Dim_Shift)
ALTER TABLE FactHumanResource
ADD CONSTRAINT FK_FactHumanResource_DimShift
FOREIGN KEY (ShiftKey) REFERENCES Dim_Shift(ShiftKey);

-- Thêm khóa ngoại cho TerritoryKey (liên kết với Dim_Territory)
ALTER TABLE FactHumanResource
ADD CONSTRAINT FK_FactHumanResource_DimTerritory
FOREIGN KEY (TerritoryKey) REFERENCES Dim_Territory(TerritoryKey);

-- Thêm khóa ngoại cho EmployeeKey (liên kết với Dim_Employee)
ALTER TABLE FactHumanResource
ADD CONSTRAINT FK_FactHumanResource_DimEmployee
FOREIGN KEY (EmployeeKey) REFERENCES Dim_Employee(EmployeeKey);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_DimCustomer
FOREIGN KEY (CustomerID) REFERENCES Dim_Customer(CustomerKey);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_DimProduct
FOREIGN KEY (ProductID) REFERENCES Dim_Product(ProductKey);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_DimTerritory
FOREIGN KEY (TerritoryKey) REFERENCES Dim_Territory(TerritoryKey);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_DimDate
FOREIGN KEY (DateKey) REFERENCES Dim_Time(DateKey);

-- Xóa khóa ngoại cho HireDate (liên kết với Dim_Time)
ALTER TABLE FactHumanResource
DROP CONSTRAINT IF EXISTS FK_FactHumanResource_Dim_Time;

-- Xóa khóa ngoại cho ShiftKey (liên kết với Dim_Shift)
ALTER TABLE FactHumanResource
DROP CONSTRAINT IF EXISTS FK_FactHumanResource_DimShift;

-- Xóa khóa ngoại cho TerritoryKey (liên kết với Dim_Territory)
ALTER TABLE FactHumanResource
DROP CONSTRAINT IF EXISTS FK_FactHumanResource_DimTerritory;

-- Xóa khóa ngoại cho EmployeeKey (liên kết với Dim_Employee)
ALTER TABLE FactHumanResource
DROP CONSTRAINT IF EXISTS FK_FactHumanResource_DimEmployee;

-- Xóa khóa ngoại cho TrainingKey (liên kết với Dim_Training) 
ALTER TABLE FactHumanResource
DROP CONSTRAINT IF EXISTS FK_FactHumanResource_Dim_Training;

-- Xóa khóa ngoại cho CustomerID (liên kết với Dim_Customer)
ALTER TABLE FactSales
DROP CONSTRAINT IF EXISTS FK_FactSales_DimCustomer;

-- Xóa khóa ngoại cho ProductID (liên kết với Dim_Product)
ALTER TABLE FactSales
DROP CONSTRAINT IF EXISTS FK_FactSales_DimProduct;

-- Xóa khóa ngoại cho TerritoryKey (liên kết với Dim_Territory)
ALTER TABLE FactSales
DROP CONSTRAINT IF EXISTS FK_FactSales_DimTerritory;

-- Xóa khóa ngoại cho DateKey (liên kết với Dim_Time)
ALTER TABLE FactSales
DROP CONSTRAINT IF EXISTS FK_FactSales_DimDate;
