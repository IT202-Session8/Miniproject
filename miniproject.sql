CREATE DATABASE IF NOT EXISTS sales_management;
USE sales_management;

CREATE TABLE customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    fullname VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender TINYINT,
    dob DATE NOT NULL
);

CREATE TABLE category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES category(category_id)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);

CREATE TABLE order_detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES product(product_id)
);

INSERT INTO customer (fullname, email, gender, dob) VALUES
('Nguyễn Văn F', 'nvf@example.com', 1, '2005-05-15'),
('Nguyễn Văn A', 'nva@example.com', 1, '1998-10-20'),
('Trần Thị B', 'ttb@example.com', 0, '2000-01-01'),
('Lê Văn C', 'lvc@example.com', 1, '2010-12-05'),
('Phạm Thị D', 'ptd@example.com', 0, '1995-07-22'),
('Hoàng Văn E', 'hve@example.com', 1, '2008-03-10');

INSERT INTO category (category_name) VALUES
('Điện tử'),
('Gia dụng'),
('Thời trang'),
('Sách'),
('Thể thao');

INSERT INTO product (product_name, price, category_id) VALUES
('Laptop Dell', 1500.00, 1),
('Điện thoại iPhone', 1000.00, 1),
('Nồi cơm điện', 50.00, 2),
('Áo thun', 15.00, 3),
('Sách SQL', 20.00, 4),
('Giày chạy bộ', 80.00, 5),
('Bàn ủi', 30.00, 2);

INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2023-10-01', 'Completed'),
(2, '2023-10-05', 'Completed'),
(3, '2023-10-10', 'Completed'),
(1, '2023-10-15', 'Pending'),
(4, '2023-10-20', 'Cancelled');

INSERT INTO order_detail (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 1500.00),
(1, 4, 2, 15.00),
(2, 2, 1, 1000.00),
(3, 3, 1, 50.00),
(4, 5, 3, 20.00),
(5, 6, 1, 80.00);

UPDATE product 
SET price = 1200.00 
WHERE product_name = 'Điện thoại iPhone';

UPDATE customer 
SET email = 'nvf.updated@example.com' 
WHERE fullname = 'Nguyễn Văn F';

DELETE FROM order_detail WHERE order_id = 5;
DELETE FROM orders WHERE order_id = 5;

SELECT 
    fullname AS 'ho_ten', 
    email AS 'email', 
    CASE 
        WHEN gender = 1 THEN 'Nam'
        WHEN gender = 0 THEN 'Nữ'
        ELSE 'Khác'
    END AS 'gioi_tinh'
FROM customer;

SELECT 
    fullname, 
    dob, 
    (YEAR(NOW()) - YEAR(dob)) AS age
FROM customer
ORDER BY age ASC
LIMIT 3;

SELECT 
    o.order_id, 
    o.order_date, 
    o.status, 
    c.fullname AS customer_name
FROM orders o
INNER JOIN customer c ON o.customer_id = c.customer_id;

SELECT 
    c.category_name, 
    COUNT(p.product_id) AS total_products
FROM category c
JOIN product p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT product_name, price 
FROM product 
WHERE price > (SELECT AVG(price) FROM product);

SELECT * FROM customer 
WHERE customer_id NOT IN (SELECT customer_id FROM orders);

SELECT 
    c.category_name, 
    SUM(od.quantity * od.unit_price) AS category_revenue
FROM category c
JOIN product p ON c.category_id = p.category_id
JOIN order_detail od ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.quantity * od.unit_price) > (
    SELECT AVG(order_total) 
    FROM (
        SELECT SUM(quantity * unit_price) AS order_total 
        FROM order_detail 
        GROUP BY order_id
    ) AS avg_revenue_per_order
) * 1.2;

SELECT p1.product_name, p1.price, c.category_name
FROM product p1
JOIN category c ON p1.category_id = c.category_id
WHERE p1.price = (
    SELECT MAX(p2.price) 
    FROM product p2 
    WHERE p2.category_id = p1.category_id
);

SELECT fullname 
FROM customer 
WHERE customer_id IN (
    SELECT customer_id 
    FROM orders 
    WHERE order_id IN (
        SELECT order_id 
        FROM order_detail 
        WHERE product_id IN (
            SELECT product_id 
            FROM product 
            WHERE category_id IN (
                SELECT category_id 
                FROM category 
                WHERE category_name = 'Điện tử'
            )
        )
    )
);