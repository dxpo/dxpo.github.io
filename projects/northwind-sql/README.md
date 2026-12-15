# Northwind sales analysis in SQL Server

25 questions a sales manager would ask: top customers, best and worst products, worst sales month, best salesperson, revenue by region, items to re-order, and customers not sold to in a given year.

Highlights: one consistent definition of net sales, LEFT JOINs so customers without orders and employees without managers are never silently dropped, `TOP ... WITH TIES` for honest rankings, and `OFFSET / FETCH` for the second-best customer.

File: `northwind_sales_analysis.sql`
