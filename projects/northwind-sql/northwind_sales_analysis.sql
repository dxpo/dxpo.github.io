/*  Northwind sales analysis in SQL Server
    Akinola (Dipo) Oladimeji

    25 questions a sales manager would ask of the Northwind trading
    database: customers, products, salespeople, regions and stock.

    Net sales are calculated the same way throughout, from Order Details:
        UnitPrice * Quantity * (1 - Discount)
    so discounts are always taken off.
*/

USE Northwind;
go

-- Q1. How many customers does Northwind have?
SELECT COUNT(*) AS NumberOfCustomers
FROM Customers;
go

-- Q2. City with the most customers
SELECT TOP 1 City, COUNT(*) AS NumberOfCustomers
FROM Customers
GROUP BY City
ORDER BY NumberOfCustomers DESC;
go

-- Q3. Customers with the letter F anywhere in the company name
SELECT COUNT(*) AS CustomersWithF
FROM Customers
WHERE CompanyName LIKE '%F%';
go

-- Q4. Number of customers in each US city
SELECT City, COUNT(*) AS NumberOfCustomers
FROM Customers
WHERE Country = 'USA'
GROUP BY City
ORDER BY NumberOfCustomers DESC, City;
go

-- Q5. Top three non-US cities by number of customers
-- (Buenos Aires, Madrid and Rio de Janeiro tie for 3rd place, so WITH TIES shows all of them)
SELECT TOP 3 WITH TIES City, Country, COUNT(*) AS NumberOfCustomers
FROM Customers
WHERE Country <> 'USA'
GROUP BY City, Country
ORDER BY NumberOfCustomers DESC;
go

-- Q6. Top customer of all time by dollar value
SELECT TOP 1 c.CustomerID, c.CompanyName,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS LifetimeSales
FROM Customers c
INNER JOIN Orders o ON o.CustomerID = c.CustomerID
INNER JOIN [Order Details] od ON od.OrderID = o.OrderID
GROUP BY c.CustomerID, c.CompanyName
ORDER BY LifetimeSales DESC;
go

-- Q7. Second-best customer in 1997 by dollar value
-- (sort highest to lowest, skip the first row, take the next one)
SELECT c.CustomerID, c.CompanyName,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Sales1997
FROM Customers c
INNER JOIN Orders o ON o.CustomerID = c.CustomerID
INNER JOIN [Order Details] od ON od.OrderID = o.OrderID
WHERE YEAR(o.OrderDate) = 1997
GROUP BY c.CustomerID, c.CompanyName
ORDER BY Sales1997 DESC
OFFSET 1 ROWS FETCH NEXT 1 ROWS ONLY;
go

-- Q8. Top 3 countries we ship to, by number of orders
SELECT TOP 3 ShipCountry, COUNT(*) AS NumberOfOrders
FROM Orders
GROUP BY ShipCountry
ORDER BY NumberOfOrders DESC;
go

-- Q9. Shipper we use the most, by number of orders shipped
SELECT TOP 1 s.ShipperID, s.CompanyName, COUNT(*) AS OrdersShipped
FROM Orders o
INNER JOIN Shippers s ON s.ShipperID = o.ShipVia
WHERE o.ShippedDate IS NOT NULL
GROUP BY s.ShipperID, s.CompanyName
ORDER BY OrdersShipped DESC;
go

-- Q10. Employees with their manager's name
-- (LEFT JOIN keeps Andrew Fuller, who doesn't report to anyone)
SELECT e.EmployeeID, e.LastName, e.FirstName,
       m.LastName AS ManagerLastName, m.FirstName AS ManagerFirstName
FROM Employees e
LEFT JOIN Employees m ON m.EmployeeID = e.ReportsTo
ORDER BY e.EmployeeID;
go

-- Q11. Last names of employees born in February
SELECT LastName
FROM Employees
WHERE MONTH(BirthDate) = 2;
go

-- Q12. Employees and their territories, sorted by territory then last name
-- (an employee shows up once for each territory they cover)
SELECT e.LastName, e.FirstName, RTRIM(t.TerritoryDescription) AS Territory
FROM Employees e
INNER JOIN EmployeeTerritories et ON et.EmployeeID = e.EmployeeID
INNER JOIN Territories t ON t.TerritoryID = et.TerritoryID
ORDER BY Territory, e.LastName;
go

-- Q13. Best-selling product of all time by dollar value
SELECT TOP 1 p.ProductID, p.ProductName,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS TotalSales
FROM Products p
INNER JOIN [Order Details] od ON od.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalSales DESC;
go

-- Q14. Worst-selling product by dollar value (only products sold at least once)
-- (INNER JOIN leaves out anything that was never sold)
SELECT TOP 1 p.ProductID, p.ProductName,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS TotalSales
FROM Products p
INNER JOIN [Order Details] od ON od.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalSales ASC;
go

-- Q15. Worst month for sales across all time (each month of each year)
SELECT TOP 1 YEAR(o.OrderDate) AS SalesYear, MONTH(o.OrderDate) AS SalesMonth,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS MonthlySales
FROM Orders o
INNER JOIN [Order Details] od ON od.OrderID = o.OrderID
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
ORDER BY MonthlySales ASC;
go

-- Q16. Best salesperson by dollar value of their orders
SELECT TOP 1 e.EmployeeID, e.FirstName, e.LastName,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS TotalSales
FROM Employees e
INNER JOIN Orders o ON o.EmployeeID = e.EmployeeID
INNER JOIN [Order Details] od ON od.OrderID = o.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName
ORDER BY TotalSales DESC;
go

-- Q17. Product report ordered by category
SELECT p.ProductID, p.ProductName, s.CompanyName AS SupplierName,
       c.CategoryName AS ProductCategory
FROM Products p
LEFT JOIN Suppliers s ON s.SupplierID = p.SupplierID
LEFT JOIN Categories c ON c.CategoryID = p.CategoryID
ORDER BY c.CategoryName, p.ProductName;
go

-- Q18. Number of employees in each sales region
-- (COUNT DISTINCT so an employee with several territories in a region is only counted once)
SELECT RTRIM(r.RegionDescription) AS Region, COUNT(DISTINCT et.EmployeeID) AS NumberOfEmployees
FROM Region r
INNER JOIN Territories t ON t.RegionID = r.RegionID
INNER JOIN EmployeeTerritories et ON et.TerritoryID = t.TerritoryID
GROUP BY r.RegionDescription
ORDER BY Region;
go

-- Q19. Sales in dollars for each region
-- (an order belongs to the region of the employee who took it; the inner query
--  lists each employee once per region so their sales aren't double counted)
SELECT RTRIM(r.RegionDescription) AS Region,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS RegionSales
FROM Region r
INNER JOIN (SELECT DISTINCT et.EmployeeID, t.RegionID
            FROM EmployeeTerritories et
            INNER JOIN Territories t ON t.TerritoryID = et.TerritoryID) er
        ON er.RegionID = r.RegionID
INNER JOIN Orders o ON o.EmployeeID = er.EmployeeID
INNER JOIN [Order Details] od ON od.OrderID = o.OrderID
GROUP BY r.RegionDescription
ORDER BY RegionSales DESC;
go

-- Q20. Average value of a sales order
-- (total each order first, then take the average of those totals)
SELECT AVG(OrderTotal) AS AverageOrderValue
FROM (SELECT OrderID, SUM(UnitPrice * Quantity * (1 - Discount)) AS OrderTotal
      FROM [Order Details]
      GROUP BY OrderID) ot;
go

-- Q21. Orders worth more than the average order value
SELECT o.OrderID, o.OrderDate, c.CompanyName AS CustomerName,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS OrderTotal
FROM Orders o
INNER JOIN Customers c ON c.CustomerID = o.CustomerID
INNER JOIN [Order Details] od ON od.OrderID = o.OrderID
GROUP BY o.OrderID, o.OrderDate, c.CompanyName
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) >
       (SELECT AVG(OrderTotal)
        FROM (SELECT OrderID, SUM(UnitPrice * Quantity * (1 - Discount)) AS OrderTotal
              FROM [Order Details]
              GROUP BY OrderID) ot)
ORDER BY OrderTotal DESC;
go

-- Q22. All customers with their total sales, including customers with no orders yet
-- (LEFT JOINs keep every customer; ISNULL shows 0 instead of NULL)
SELECT c.CustomerID, c.CompanyName AS CustomerName,
       ISNULL(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 0) AS TotalSales
FROM Customers c
LEFT JOIN Orders o ON o.CustomerID = c.CustomerID
LEFT JOIN [Order Details] od ON od.OrderID = o.OrderID
GROUP BY c.CustomerID, c.CompanyName
ORDER BY TotalSales DESC;
go

-- Q23. Products that need to be re-ordered (stock is below the reorder level), not discontinued
SELECT ProductID, ProductName, UnitsInStock, UnitsOnOrder, ReorderLevel
FROM Products
WHERE UnitsInStock < ReorderLevel
  AND Discontinued = 0
ORDER BY ProductName;
go

-- Q24. Customers we made a sale to in 1996
SELECT DISTINCT c.CustomerID, c.CompanyName
FROM Customers c
INNER JOIN Orders o ON o.CustomerID = c.CustomerID
WHERE YEAR(o.OrderDate) = 1996
ORDER BY c.CompanyName;
go

-- Q25. Customers we did NOT make a sale to in 1996
-- (LEFT JOIN to the 1996 buyers; anyone without a match didn't buy that year)
SELECT c.CustomerID, c.CompanyName
FROM Customers c
LEFT JOIN (SELECT DISTINCT CustomerID
           FROM Orders
           WHERE YEAR(OrderDate) = 1996) b96
       ON b96.CustomerID = c.CustomerID
WHERE b96.CustomerID IS NULL
ORDER BY c.CompanyName;
go
