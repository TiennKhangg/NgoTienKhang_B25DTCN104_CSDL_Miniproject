CREATE DATABASE session08;
USE session08;

CREATE TABLE Customers(
	customer_id INT PRIMARY KEY,
    customer_name VARCHAR (255) NOT NULL,
    customer_number VARCHAR (10) NOT NULL,
    customer_email VARCHAR (50) NOT NULL,
    customer_address VARCHAR(255) NOT NULL,
    gender VARCHAR (10) NOT NULL,
    customer_birth INT
);

CREATE TABLE Categories(
	category_id INT PRIMARY KEY,
    category_name VARCHAR (255) NOT NULL
);

CREATE TABLE Products(
	product_id INT PRIMARY KEY,
    product_name VARCHAR (255) NOT NULL,
    price DECIMAL (10,2) CHECK (price > 0),
    category_id INT,
    FOREIGN KEY ( category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders(
	order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAl(10,2),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Orders_Detail(
	detail_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    total_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);
DROP TABLE Customers;
INSERT INTO Customers(customer_id, customer_name, gender, customer_birth, customer_email, customer_number, customer_address)
VALUES
(1, 'Nguyen Van A','Nam', 2000, 'a@gmail.com', '0901111111', 'Ha Noi'),
(2, 'Tran Thi B','Nữ', 2005, 'b@gmail.com', '0902222222', 'Hai Phong'),
(3, 'Le Van C','Nam', 2007, 'c@gmail.com', '0903333333', 'Da Nang'),
(4, 'Pham Thi D','Nữ', 2007, 'd@gmail.com', '0904444444', 'Ho Chi Minh'),
(5, 'Hoang Van E','Nam', 2001, 'e@gmail.com', '0905555555', 'Hue');

INSERT INTO Categories(category_id, category_name)
VALUES
(11, 'Laptop'),
(12,'Phone'),
(13,'Tablet'),
(14,'Accessory'),
(15,'Smartwatch');

INSERT INTO Products(product_id,product_name, price,category_id)
VALUES
(1,'MacBook Air M2', 2500, 11),
(2,'Dell XPS 13', 1800, 11),
(3,'iPhone 15', 1200, 12),
(4,'iPad Pro', 1300, 13),
(5,'AirPods Pro', 250, 14);

INSERT INTO Orders(order_id, customer_id, order_date, total_amount)
VALUES
(1, 1, '2026-04-20', 37000000),
(2, 2, '2026-04-21', 12000000),
(3, 3, '2026-04-22', 15500000),
(4, 4, '2026-04-22', 25000000),
(5, 5, '2026-04-23', 2500000);

INSERT INTO Orders_Detail(detail_id, order_id, product_id, quantity, total_price )
VALUES
(1, 1, 1, 1, 2500),
(2, 1, 3, 1, 1200),
(3, 2, 3, 1, 1200),
(4, 3, 4, 1, 1300),
(5, 5, 5, 1, 250);

UPDATE Orders
SET total_amount = 5000000
WHERE order_id = 5;

UPDATE Customers
SET customer_email = 'skibidi@gmail.com'
WHERE customer_id = 1;

SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM Customers
WHERE customer_id = 5;
-- 1
SELECT customer_name AS 'Họ tên cúng cơm', customer_email AS 'Email',
	CASE
		WHEN gender = 'Nam' then 'Nam'
        WHEN gender = 'Nữ' then 'Nữ'
	END AS 'Giới tính'
FROM Customers;
-- 2
SELECT
customer_name AS'Họ và tên',
customer_birth AS 'Năm sinh',
YEAR(NOW()) - customer_birth AS 'age'
FROM Customers
ORDER BY 'age'
LIMIT 3;
-- 3
SELECT  o.order_id, o.order_date, c.customer_name
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id;
-- 4
SELECT 
c.category_name,
COUNT(p.product_id) AS 'Product Count'
FROM Categories c
JOIN Products p
	ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;
-- 5
SELECT
product_name,
price
FROM Products
WHERE price > (SELECT AVG(price) FROM Products);
-- 6
SELECT
customer_name,
customer_email,
customer_number
FROM Customers
WHERE(customer_id NOT IN (SELECT customer_id FROM Products));
-- 7
SELECT 
    c.category_name,
    SUM(od.total_price) AS total_revenue
FROM Categories c
JOIN Products p 
    ON c.category_id = p.category_id
JOIN Orders_Detail od 
    ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.total_price) > (
    SELECT AVG(category_revenue) * 1.2
    FROM (
        SELECT 
            SUM(od2.total_price) AS category_revenue
        FROM Products p2
        JOIN Orders_Detail od2 
            ON p2.product_id = od2.product_id
        GROUP BY p2.category_id
    ) AS avg_table
);
-- 8
SELECT 
    p.product_name,
    p.price,
    p.category_id
FROM Products p
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM Products p2
    WHERE p2.category_id = p.category_id
);
-- 9
SELECT customer_name
FROM Customers
WHERE customer_id IN (
    SELECT o.customer_id
    FROM Orders o
    WHERE o.order_id IN (
        SELECT od.order_id
        FROM Orders_Detail od
        WHERE od.product_id IN (
            SELECT p.product_id
            FROM Products p
            WHERE p.category_id = (
                SELECT c.category_id
                FROM Categories c
                WHERE c.category_name = 'Điện tử'
            )
        )
    )
);