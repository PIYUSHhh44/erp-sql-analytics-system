-- Advanced Window Function Queries
Use AdventureWorks2022;

-- 1. Month-Over-Month (MOM) Revenue Growth
WITH MonthlySales AS (
	SELECT
		FORMAT(OrderDate, 'yyyy-MM') AS SalesMonth,
		SUM(TotalDue) AS Revenue
	FROM Sales.SalesOrderHeader
	GROUP BY FORMAT(OrderDate, 'yyyy-MM')
)
SELECT 
	SalesMonth,
	Revenue,
	LAG(Revenue) OVER (ORDER BY SalesMonth) AS PrevMonthRevenue,
	Revenue - LAG(Revenue) OVER (ORDER BY SalesMonth) AS MOM_Growth
FROM MonthlySales
ORDER BY SalesMonth;

-- 2. Year-over-Year (YOY) Revenue Growth
WITH YearlySales AS (
	SELECT 
		YEAR(OrderDate) AS SalesYear,
		SUM(TotalDue) AS Revenue
	FROM Sales.SalesOrderHeader
	GROUP BY YEAR(OrderDate)
)
SELECT 
	SalesYear,
	Revenue,
	LAG(Revenue) OVER (ORDER BY SalesYear) AS LastYearRevenue,
	ROUND(
		(Revenue - LAG(Revenue) OVER (ORDER BY SalesYear)) * 100.0 /
		LAG(Revenue) OVER (ORDER BY SalesYear), 2
	) AS YOY_Growth_Percent
FROM YearlySales
ORDER BY SalesYear;


-- 3. Top Products Per Category (Ranking Inside Group)
SELECT * 
FROM(
	SELECT
		pc.Name as Category,
		p.Name as Product,
		SUM(sod.LineTotal) AS Revenue,
		RANK() OVER (
			PARTITION BY pc.Name
			ORDER BY SUM(sod.LineTotal) DESC
		) AS ProductRank
	FROM Sales.SalesOrderDetail sod
	JOIN Production.Product p
		ON sod.ProductID = p.ProductID
	JOIN Production.ProductSubcategory ps
		ON p.ProductSubcategoryID = ps.ProductSubcategoryID
	JOIN Production.ProductCategory pc
		ON ps.ProductCategoryID = pc.ProductCategoryID
	GROUP BY pc.Name, p.Name
) t
WHERE ProductRank <= 3
ORDER BY Category, ProductRank;


-- 4. SalesPerson Performance Ranking
SELECT
	sp.BusinessEntityID,
	SUM(soh.TotalDue) AS TotalSales,
	RANK() OVER (ORDER BY SUM(soh.TotalDue) DESC) AS SalesRank
FROM Sales.SalesPerson sp
JOIN Sales.SalesOrderHeader soh
	ON sp.BusinessEntityID = soh.SalesPersonID
GROUP BY sp.BusinessEntityID;


-- 5. Inventory Stock Aging (Detect Dead Lock)
SELECT
	p.ProductID,
	p.Name,
	pi.Quantity,
	ROW_NUMBER() OVER (
		PARTITION BY p.ProductID
		ORDER BY pi.ModifiedDate
	) AS StockSequence
FROM Production.Product p
JOIN Production.ProductInventory pi
	ON p.ProductID = pi.ProductID;


-- 6. Customer Purchase Frequency Analysis
SELECT
	CustomerID,
	OrderDate,
	LAG(OrderDate) OVER (
		PARTITION BY CustomerID
		ORDER BY OrderDate
	) AS PreviousOrderDate,
	DATEDIFF(
		DAY,
		LAG(OrderDate) OVER (
			PARTITION BY CustomerID
			ORDER BY OrderDate
		),
		OrderDate
	) AS DaysBetweenOrders
FROM Sales.SalesOrderHeader;


-- 7. Running Total of Revenue
SELECT
	OrderDate,
	TotalDue,
	SUM(TotalDue) OVER (
		ORDER BY OrderDate
		ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
	) AS CumulativeRevenue
FROM Sales.SalesOrderHeader
ORDER BY OrderDate;


