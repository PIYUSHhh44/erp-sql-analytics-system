-- Enterprise Stored Procedures
Use AdventureWorks2022;

-- 1. Create New Sales Orders (Transactional Logic)
--Order placed through application
ALTER PROCEDURE usp_CreateSalesOrder
	@CustomerID INT,
	@OrderDate DATE,
	@SubTotal MONEY,
	@TaxAmt MONEY,
	@Freight MONEY
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@BillToAddressID INT,
        @ShipToAddressID INT,
        @ShipMethodID INT,
        @TerritoryID INT;

	BEGIN TRY

		BEGIN TRANSACTION;

		SELECT TOP 1
			@BillToAddressID = a.AddressID,
			@ShipToAddressID = a.AddressID
		FROM Sales.Customer c
		JOIN Person.BusinessEntityAddress bea
			ON c.PersonID = bea.BusinessEntityID
		JOIN Person.Address a
			ON bea.AddressID = a.AddressID
		WHERE c.CustomerID = @CustomerID;


		SELECT TOP 1
			@ShipMethodID = ShipMethodID
		FROM Purchasing.ShipMethod
		ORDER BY ShipMethodID;


		SELECT
			@TerritoryID = TerritoryID
		FROM Sales.Customer
		WHERE CustomerID = @CustomerID;



		INSERT INTO Sales.SalesOrderHeader
		(
			CustomerID, OrderDate, DueDate, Status, SubTotal, TaxAmt, Freight, ShipMethodID, BillToAddressID, ShipToAddressID, TerritoryID
		)
		VALUES
		(
			@CustomerID, @OrderDate, DATEADD(DAY, 7, @OrderDate), 1, @SubTotal, @TaxAmt, @Freight, @ShipMethodID, @BillToAddressID, @ShipToAddressID, @TerritoryID
		);

		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION;
		THROW;
	END CATCH;
END;
GO


EXEC usp_CreateSalesOrder
    @CustomerID = 23432,
    @OrderDate = '2012-12-13',
    @SubTotal  = 15000,
    @TaxAmt    = 1200,
    @Freight   = 283.39;



-- 2. Cancel Sales Order
-- For canceling the sales order by customer
CREATE PROCEDURE usp_CancelSalesOrder
	@SalesOrderID INT
AS
BEGIN
	UPDATE Sales.SalesOrderHeader
	SET Status = 6
	WHERE SalesOrderID = @SalesOrderID;
END;

EXEC usp_CancelSalesOrder
	@SalesOrderID = 23432;


SELECT *
FROM Sales.SalesOrderHeader
WHERE SalesOrderID = 43666;


-- 3. Update Product Price
-- Product Master Control

CREATE PROCEDURE usp_UpdateProductPrice
	@ProductID INT,
	@NewPrice MONEY
AS
BEGIN
	UPDATE Production.Product
	SET ListPrice = @NewPrice
	WHERE ProductID = @ProductID
END;


EXEC usp_UpdateProductPrice
	@ProductID = 808,
	@NewPrice = 69.6969;


SELECT * FROM Production.Product
WHERE ProductID = 809;



-- 4. Reorder Inventory
-- For Inventory Drop Below Threshold
CREATE PROCEDURE usp_ReorderInventory
	@ProductID INT,
	@Quantity INT
AS
BEGIN
	UPDATE Production.ProductInventory
	SET Quantity = Quantity + @Quantity
	WHERE ProductID = @ProductID;
END;


EXEC usp_ReorderInventory
	@ProductID = 808,
	@Quantity = 120

SELECT *
FROM Production.ProductInventory
WHERE ProductID = 809;




-- 5. Check Customer Credit Limit
-- Prevents High-Risk Order of larger quantity that the stock
ALTER PROCEDURE usp_CheckCustomerCredit
	@CustomerID INT
AS
BEGIN
	SELECT
		CustomerID,
		SUM(TotalDue) AS OutstandingAmount
	FROM Sales.SalesOrderHeader
	WHERE CustomerID = @CustomerID
		AND Status IN (1,2)
	GROUP BY CustomerID;
END;


EXEC usp_CheckCustomerCredit
	@CustomerID = 1;





-- 6. Employee Sales Contribution
-- For Performance Reviews of the Employee

ALTER PROCEDURE usp_GetEmployeeSalesContribution
	@EmployeeID INT
AS
BEGIN
	SELECT
		SalesPersonID,
		COUNT(SalesOrderID) AS OrdersHandled,
		SUM(TotalDue) AS TotalSales
	FROM Sales.SalesOrderHeader
	WHERE SalesPersonID = @EmployeeID
	GROUP BY SalesPersonID
END;

EXEC usp_GetEmployeeSalesContribution
	@EmployeeID = 277;


SELECT *
FROM Sales.SalesOrderHeader;



-- 7. Customer Last Purchase Details
-- For Customer Support
CREATE PROCEDURE usp_GetCustomerLastPurchase
	@CustomerID INT
AS
BEGIN
	SELECT TOP 1
		SalesOrderID,
		OrderDate,
		TotalDue
	FROM Sales.SalesOrderHeader
	WHERE CustomerID = @CustomerID
	ORDER BY OrderDate DESC;
END;

EXEC usp_GetCustomerLastPurchase
	@CustomerID = 23254;



-- 8. Supplier Purchase Summary
-- Procurement Managers Only
CREATE PROCEDURE usp_GetSupplierPurchaseSummary
	@VendorID INT
AS
BEGIN
	SELECT
		poh.PurchaseOrderID,
		poh.OrderDate,
		SUM(pod.LineTotal) AS PurchaseAmount
	FROM Purchasing.PurchaseOrderHeader poh
	JOIN Purchasing.PurchaseOrderDetail pod
		ON poh.PurchaseOrderID = pod.PurchaseOrderID
	WHERE poh.VendorID = @VendorID
	GROUP BY poh.PurchaseOrderID, poh.OrderDate;
END;

EXEC usp_GetSupplierPurchaseSummary
	@VendorID = 1570;

SELECT *
FROM Purchasing.PurchaseOrderHeader;




-- 9. Soft Delete Product
-- For Never Deleting the records permanently
CREATE PROCEDURE usp_DeactivateProduct
	@ProductID INT
AS
BEGIN
	UPDATE Production.Product
	SET DiscontinuedDate = GETDATE()
	WHERE ProductID = @ProductID;
END;


EXEC usp_DeactivateProduct
	@ProductID = 1;




-- 10. Daily Sales Validation Check
-- For Everyday Sales Operation Check.
CREATE PROCEDURE usp_ValidateDailySales
	@CheckDate DATE
AS
BEGIN
	SELECT
		COUNT(*) AS TotalOrder,
		SUM(TotalDue) AS DailyRevenue
	FROM Sales.SalesOrderHeader
	WHERE CAST(OrderDate as DATE) = @CheckDate;
END;


EXEC usp_ValidateDailySales
	@CheckDate = '2011-06-17';






-- Advanced ERP Stored Procedures

-- 1. Customer 360 Profile Procedure
-- For Customer Detail, Total Orders, Lifetime Revenue, First & Last purchase, Average Order Value
CREATE PROCEDURE usp_GetCustomerProfile
	@CustomerID INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		c.CustomerID,
		COUNT(soh.SalesOrderID) AS TotalOrders,
		SUM(soh.TotalDue) AS LifeTimeRevenue,
		MIN(soh.OrderDate) AS FirstOrderDate,
		MAX(soh.OrderDate) AS LastOrderDate,
		AVG(soh.TotalDue) AS AvgOrderValue
	FROM Sales.Customer c
	LEFT JOIN Sales.SalesOrderHeader soh
		ON c.CustomerID = soh.CustomerID
	WHERE c.CustomerID = @CustomerID
	GROUP BY c.CustomerID;
END;

EXEC usp_GetCustomerProfile
	@CustomerID = 13254;





-- 2. Profitability Analysis By Product
-- For Analysing Sales Revenue, Procurement Cost, Proft & Margin %
CREATE PROCEDURE USP_ProductProfitabilityAnalysis
AS
BEGIN
	SET NOCOUNT ON;

	WITH SalesRevenue AS (
		SELECT
			sod.ProductID,
			SUM(sod.LineTotal) AS Revenue
		FROM Sales.SalesOrderDetail sod
		GROUP BY sod.ProductID
	),
	PurchaseCost AS (
		SELECT
			pod.ProductID,
			SUM(pod.LineTotal) AS Cost
		FROM Purchasing.PurchaseOrderDetail pod
		GROUP BY pod.ProductID
	)
	SELECT
		p.ProductID,
		p.Name,
		sr.Revenue,
		pc.Cost,
		(sr.Revenue - pc.Cost) AS Profit,
		ROUND(
			(sr.Revenue - pc.Cost) * 100.0 / NULLIF(sr.Revenue, 0), 2
		) AS ProfitMarginPercent
	FROM Production.Product p
	LEFT JOIN SalesRevenue sr ON p.ProductID = sr.ProductID
	LEFT JOIN PurchaseCost pc ON p.ProductID = pc.ProductID
END;


EXEC USP_ProductProfitabilityAnalysis;





-- 3. Automated Inventory Reorder Recommendation
-- For MRP Planning System, Check current stock, compares with reorder point, Suggests reorder quantity
CREATE PROCEDURE usp_GenerateInventoryReorderPlan
	@ReorderLevel INT,
	@ReorderQty INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		p.ProductID,
		p.Name,
		SUM(pi.Quantity) AS CurrentStock,
		@ReorderLevel AS ReorderLevel,
		CASE
			WHEN SUM(pi.Quantity) < @ReorderLevel
			THEN @ReorderQty
			ELSE 0
		END AS SuggestReorderQty
	FROM Production.Product p
	JOIN Production.ProductInventory pi
		ON p.ProductID = pi.ProductID
	GROUP BY p.ProductID, p.Name;
END;

EXEC usp_GenerateInventoryReorderPlan
	@ReorderLevel = 123,
	@ReorderQty = 200;







-- 4. Sales Performance Trend with Ranking
-- For Quarterly performance evaluation & Incentives
-- Sales per employee, ranking, percent contribution
CREATE PROCEDURE usp_SalespersonPerformanceTrend
AS
BEGIN
	SET NOCOUNT ON;

	WITH SalesByPerson AS (
		SELECT
			SalesPersonID,
			SUM(TotalDue) AS TotalSales
		FROM Sales.SalesOrderHeader
		WHERE SalesPersonID IS NOT NULL
		GROUP BY SalesPersonID
	)
	SELECT
		SalesPersonID,
		TotalSales,
		RANK() OVER (ORDER BY TotalSales DESC) AS SalesRank,
		ROUND(
			TotalSales * 100.0 / SUM(TotalSales) OVER (), 2
		) AS ContributionPercent
	FROM SalesByPerson;
END;

EXEC usp_SalespersonPerformanceTrend;





-- 5. End-to-End Order Audit & Validation
-- Validates Orders, Flags missing details, Flags zero-value orders
CREATE PROCEDURE 
	@StartDate DATE,
	@EndDate DATE
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		soh.SalesOrderID,
		soh.OrderDate,
		soh.CustomerID,
		soh.TotalDue,
		COUNT(sod.SalesOrderDetailID) AS ItemCount,
		CASE
			WHEN COUNT(sod.SalesOrderDetailID) = 0 THEN 'NO_ITEMS'
			WHEN soh.TotalDue <= 0 THEN 'ZERO_VALUE'
			ELSE 'VALID'
		END AS OrderStatusFlag
	FROM Sales.SalesOrderHeader soh
	LEFT JOIN Sales.SalesOrderDetail sod
		ON soh.SalesOrderID = sod.SalesOrderID
	WHERE soh.OrderDate BETWEEN @StartDate AND @EndDate
	GROUP BY
		soh.SalesOrderID,
		soh.OrderDate,
		soh.CustomerID,
		soh.TotalDue;
END;



SELECT *
FROM Sales.Customer;
