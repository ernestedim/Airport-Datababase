-- Create the OnlineShoppingDB Database
CREATE DATABASE OnlineShoppingDB;
GO

-- Use the newly created database
USE OnlineShoppingDB;
GO




-- Ensure each table has a unique identifier (Primary Key)
SELECT 
    t.name AS TableName, 
    i.name AS PrimaryKeyName,
    COL_NAME(ic.object_id, ic.column_id) AS ColumnName
FROM sys.indexes i
JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
JOIN sys.tables t ON i.object_id = t.object_id
WHERE i.is_primary_key = 1
ORDER BY TableName;
GO




-- Establish Foreign Key Constraints for Orders Table: customer_id references Customers table
ALTER TABLE Orders
ADD CONSTRAINT FK_Orders_Customers
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
ON DELETE CASCADE ON UPDATE CASCADE;

-- Establish Foreign Key Constraints for Order_items Table: order_id references Orders
ALTER TABLE Order_items
ADD CONSTRAINT FK_OrderItems_Orders
FOREIGN KEY (order_id) REFERENCES Orders(order_id)
ON DELETE CASCADE ON UPDATE CASCADE;






-- Establish Foreign Key Constraints for Order_items Table: product_id references Products
ALTER TABLE Order_items
ADD CONSTRAINT FK_OrderItems_Products
FOREIGN KEY (product_id) REFERENCES Products(product_id)
ON DELETE CASCADE ON UPDATE CASCADE;











-- Payments Table: order_id references Orders
ALTER TABLE Payments
ADD CONSTRAINT FK_Payments_Orders
FOREIGN KEY (order_id) REFERENCES Orders(order_id)
ON DELETE CASCADE ON UPDATE CASCADE;



-- Q2. Names and countries of Customers Who Made Orders Between £500 and £1000
SELECT c.name, c.country 
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_items oi ON o.order_id = oi.order_id
GROUP BY c.name, c.country
HAVING SUM(oi.Total_amount) BETWEEN 500 AND 1000;













-- Q3. Total Amount Paid by UK Customers Who Bought More Than 3 Products in an order
SELECT 
    c.customer_id,
    c.name,
    SUM(py.Amount_paid) AS total_paid
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_items oi ON o.order_id = oi.order_id
JOIN Payments py ON o.order_id = py.order_id
WHERE c.country = 'UK'
GROUP BY c.customer_id, c.name
HAVING EXISTS (
    SELECT 1
    FROM Orders o2
    JOIN Order_items oi2 ON o2.order_id = oi2.order_id
    WHERE o2.customer_id = c.customer_id
    GROUP BY o2.order_id
    HAVING SUM(oi2.quantity) > 3
)
ORDER BY total_paid DESC;





-- Q4. Highest and Second Highest VAT-Inclusive Amount Paid (UK & Australia)
SELECT DISTINCT TOP 2 ROUND(p.Amount_paid * 1.122, 0) AS VAT_Inclusive_Amount
FROM Payments p
JOIN Orders o ON p.order_id = o.order_id
JOIN Customers c ON o.customer_id = c.customer_id
WHERE c.country IN ('UK', 'Australia')
ORDER BY VAT_Inclusive_Amount DESC;


-- Q5. Total Quantity Purchased Per Product
SELECT DISTINCT p.product_name, SUM(oi.quantity) AS total_quantity
FROM Order_items oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_quantity;










-- Q6. Stored Procedure: Apply 5% Discount to High-Spending Laptop or Smartphone Buyers
GO
CREATE PROCEDURE ApplyDiscountForHighSpenders
AS
BEGIN
    UPDATE p
    SET p.Amount_paid = p.Amount_paid * 0.95
    FROM Payments p
    JOIN Orders o ON p.order_id = o.order_id
    JOIN Order_items oi ON o.order_id = oi.order_id
    JOIN Products pr ON oi.product_id = pr.product_id
    WHERE pr.product_name IN ('laptop', 'smartphone')
      AND p.Amount_paid >= 17000;
END;




-- Calling and Testing 6 Above
EXEC ApplyDiscountForHighSpenders;



-- 5 More Queries
-- 1. Get total amount spent by each customer, grouped and sorted by highest spender
SELECT c.name, c.country, SUM(oi.Total_amount) AS Total_Spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_items oi ON o.order_id = oi.order_id
GROUP BY c.name, c.country
ORDER BY Total_Spent DESC;











-- 2. List all products that were included in orders placed by customers from the UK
SELECT DISTINCT p.product_name
FROM Products p
WHERE p.product_id IN (
    SELECT oi.product_id
    FROM Order_items oi
    JOIN Orders o ON oi.order_id = o.order_id
    JOIN Customers c ON o.customer_id = c.customer_id
    WHERE c.country = 'UK'
);









-- 3. Return customers who have made at least one order
SELECT name, email
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Orders o
    WHERE o.customer_id = c.customer_id
);










-- 4. Get all payments made in the current year
SELECT payment_id, order_id, payment_date, Amount_paid
FROM Payments
WHERE YEAR(payment_date) = YEAR(GETDATE());








-- 5. List all products with total sales above £2000, ordered by total sales
SELECT p.product_name, SUM(oi.Total_amount) AS Total_Sales
FROM Order_items oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_name
HAVING SUM(oi.Total_amount) > 2000
ORDER BY Total_Sales DESC;
