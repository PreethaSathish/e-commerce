-- ======================================================
-- E-COMMERCE STORE DATABASE PROJECT (FULL SCALE)
-- Includes: 10 Views, 10 Stored Procedures, 10 Joins, 10 Triggers
-- ======================================================

DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db;
USE ecommerce_db;

-- ======================================================
-- 1. TABLE CREATION
-- ======================================================

CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15),
    address VARCHAR(200)
);

CREATE TABLE Products (
    prod_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    order_date DATE,
    status ENUM('Pending','Shipped','Delivered','Cancelled'),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    prod_id INT,
    quantity INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (prod_id) REFERENCES Products(prod_id)
);

CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    method ENUM('Credit Card','UPI','NetBanking','Cash on Delivery'),
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

CREATE TABLE Reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    prod_id INT,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comment VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (prod_id) REFERENCES Products(prod_id)
);

-- ======================================================
-- 2. SAMPLE DATA
-- ======================================================

INSERT INTO Users (name,email,phone,address) VALUES
('Arun','arun@example.com','9876543210','Chennai'),
('Priya','priya@example.com','9123456780','Bangalore'),
('Rahul','rahul@example.com','9988776655','Mumbai'),
('Sneha','sneha@example.com','9012345678','Hyderabad'),
('Vikram','vikram@example.com','9098765432','Delhi');

INSERT INTO Products (name,category,price,stock) VALUES
('Laptop','Electronics',55000,10),
('Smartphone','Electronics',20000,25),
('Headphones','Accessories',2500,50),
('Shoes','Fashion',3000,40),
('Wrist Watch','Fashion',4500,30),
('Refrigerator','Home Appliances',32000,5),
('Microwave','Home Appliances',12000,8),
('Bag','Fashion',2000,60),
('Keyboard','Electronics',1500,20),
('Chair','Furniture',4500,15);

INSERT INTO Orders (user_id, order_date, status) VALUES
(1,'2025-09-01','Delivered'),
(2,'2025-09-02','Shipped'),
(1,'2025-09-05','Pending'),
(3,'2025-09-10','Delivered'),
(4,'2025-09-12','Cancelled'),
(5,'2025-09-15','Delivered'),
(2,'2025-09-18','Pending');

INSERT INTO Order_Items (order_id,prod_id,quantity) VALUES
(1,1,1),(1,3,2),(2,2,1),(2,4,2),
(3,5,1),(4,2,1),(5,6,1),(6,7,1),
(6,8,2),(7,9,1);

INSERT INTO Payments (order_id,method,amount,payment_date) VALUES
(1,'Credit Card',60000,'2025-09-01'),
(2,'UPI',26000,'2025-09-02'),
(3,'Cash on Delivery',4500,'2025-09-05'),
(4,'NetBanking',20000,'2025-09-10'),
(5,'Credit Card',32000,'2025-09-15'),
(6,'UPI',16000,'2025-09-18');

INSERT INTO Reviews (user_id,prod_id,rating,comment) VALUES
(1,1,5,'Excellent Laptop'),
(2,2,4,'Good Smartphone'),
(3,3,3,'Average Headphones'),
(4,4,5,'Comfortable Shoes'),
(5,6,4,'Good Refrigerator'),
(2,8,5,'Nice Bag'),
(1,9,4,'Keyboard works well');

-- ======================================================
-- 3. VIEWS (10)
-- ======================================================

CREATE VIEW customer_revenue AS
SELECT U.name, SUM(P.amount) AS total_spent
FROM Users U
JOIN Orders O ON U.user_id=O.user_id
JOIN Payments P ON O.order_id=P.order_id
GROUP BY U.name;

CREATE VIEW pending_orders AS
SELECT O.order_id,U.name,O.order_date
FROM Orders O
JOIN Users U ON O.user_id=U.user_id
WHERE O.status='Pending';

CREATE VIEW top_products AS
SELECT P.name,SUM(OI.quantity) AS total_sold
FROM Products P
JOIN Order_Items OI ON P.prod_id=OI.prod_id
GROUP BY P.name
ORDER BY total_sold DESC
LIMIT 5;

CREATE VIEW orders_without_payment AS
SELECT O.order_id,U.name
FROM Orders O
LEFT JOIN Payments P ON O.order_id=P.order_id
JOIN Users U ON O.user_id=U.user_id
WHERE P.payment_id IS NULL;

CREATE VIEW high_rating_products AS
SELECT P.name,AVG(R.rating) AS avg_rating
FROM Products P
JOIN Reviews R ON P.prod_id=R.prod_id
GROUP BY P.name
HAVING avg_rating>=4;

CREATE VIEW user_order_count AS
SELECT U.name, COUNT(O.order_id) AS total_orders
FROM Users U
JOIN Orders O ON U.user_id=O.user_id
GROUP BY U.name;

CREATE VIEW product_stock_alert AS
SELECT name, stock
FROM Products
WHERE stock<5;

CREATE VIEW delivered_orders AS
SELECT O.order_id,U.name,O.order_date
FROM Orders O
JOIN Users U ON O.user_id=U.user_id
WHERE O.status='Delivered';

CREATE VIEW category_revenue AS
SELECT P.category, SUM(Pay.amount) AS revenue
FROM Products P
JOIN Order_Items OI ON P.prod_id=OI.prod_id
JOIN Orders O ON OI.order_id=O.order_id
JOIN Payments Pay ON O.order_id=Pay.order_id
GROUP BY P.category;

CREATE VIEW last_5_orders AS
SELECT O.order_id,U.name,O.order_date
FROM Orders O
JOIN Users U ON O.user_id=U.user_id
ORDER BY O.order_date DESC
LIMIT 5;

-- ======================================================
-- 4. STORED PROCEDURES (10)
-- ======================================================

DELIMITER //

CREATE PROCEDURE get_customer_orders(IN cust_id INT)
BEGIN
    SELECT O.order_id,O.order_date,O.status,P.amount
    FROM Orders O
    JOIN Payments P ON O.order_id=P.order_id
    WHERE O.user_id=cust_id;
END //

CREATE PROCEDURE get_top_customer()
BEGIN
    SELECT U.name,SUM(P.amount) AS total_spent
    FROM Users U
    JOIN Orders O ON U.user_id=O.user_id
    JOIN Payments P ON O.order_id=P.order_id
    GROUP BY U.user_id
    ORDER BY total_spent DESC
    LIMIT 1;
END //

CREATE PROCEDURE get_revenue_by_category()
BEGIN
    SELECT P.category,SUM(Pay.amount) AS revenue
    FROM Products P
    JOIN Order_Items OI ON P.prod_id=OI.prod_id
    JOIN Orders O ON OI.order_id=O.order_id
    JOIN Payments Pay ON O.order_id=Pay.order_id
    GROUP BY P.category;
END //

CREATE PROCEDURE insert_order_with_payment(IN cust_id INT,IN prod_id INT,IN qty INT,IN method VARCHAR(20))
BEGIN
    DECLARE new_order_id INT;
    DECLARE total_amt DECIMAL(10,2);

    INSERT INTO Orders(user_id,order_date,status) VALUES(cust_id,CURDATE(),'Pending');
    SET new_order_id=LAST_INSERT_ID();

    INSERT INTO Order_Items(order_id,prod_id,quantity) VALUES(new_order_id,prod_id,qty);

    SELECT price*qty INTO total_amt FROM Products WHERE prod_id=prod_id;

    INSERT INTO Payments(order_id,method,amount,payment_date) VALUES(new_order_id,method,total_amt,CURDATE());
END //

CREATE PROCEDURE get_orders_by_status(IN o_status ENUM('Pending','Shipped','Delivered','Cancelled'))
BEGIN
    SELECT O.order_id,U.name,O.status
    FROM Orders O
    JOIN Users U ON O.user_id=U.user_id
    WHERE O.status=o_status;
END //

CREATE PROCEDURE get_top_5_products()
BEGIN
    SELECT P.name,SUM(OI.quantity) AS sold
    FROM Products P
    JOIN Order_Items OI ON P.prod_id=OI.prod_id
    GROUP BY P.name
    ORDER BY sold DESC
    LIMIT 5;
END //

CREATE PROCEDURE get_products_below_stock(IN min_stock INT)
BEGIN
    SELECT name,stock FROM Products WHERE stock<min_stock;
END //

CREATE PROCEDURE get_high_rating_products()
BEGIN
    SELECT P.name,AVG(R.rating) AS avg_rating
    FROM Products P
    JOIN Reviews R ON P.prod_id=R.prod_id
    GROUP BY P.name
    HAVING avg_rating>=4;
END //

CREATE PROCEDURE get_customer_order_count(IN cust_id INT)
BEGIN
    SELECT COUNT(*) AS total_orders
    FROM Orders
    WHERE user_id=cust_id;
END //

CREATE PROCEDURE get_last_orders(IN n INT)
BEGIN
    SELECT O.order_id,U.name,O.order_date
    FROM Orders O
    JOIN Users U ON O.user_id=U.user_id
    ORDER BY O.order_date DESC
    LIMIT n;
END //

DELIMITER ;

-- ======================================================
-- 5. JOINS (10 examples)
-- ======================================================

-- 1. Order with customer
SELECT O.order_id,U.name FROM Orders O JOIN Users U ON O.user_id=U.user_id;

-- 2. Orders with products
SELECT O.order_id,P.name,OI.quantity
FROM Orders O
JOIN Order_Items OI ON O.order_id=OI.order_id
JOIN Products P ON OI.prod_id=P.prod_id;

-- 3. Orders with payments
SELECT O.order_id,U.name,P.amount
FROM Orders O
JOIN Users U ON O.user_id=U.user_id
JOIN Payments P ON O.order_id=P.order_id;

-- 4. Products with reviews
SELECT P.name,R.rating,R.comment
FROM Products P
JOIN Reviews R ON P.prod_id=R.prod_id;

-- 5. Customers with orders count
SELECT U.name,COUNT(O.order_id)
FROM Users U
JOIN Orders O ON U.user_id=O.user_id
GROUP BY U.name;

-- 6. Orders without payment
SELECT O.order_id,U.name
FROM Orders O
LEFT JOIN Payments P ON O.order_id=P.order_id
JOIN Users U ON O.user_id=U.user_id
WHERE P.payment_id IS NULL;

-- 7. Products stock alert join
SELECT P.name,OI.quantity
FROM Products P
LEFT JOIN Order_Items OI ON P.prod_id=OI.prod_id;

-- 8. Category revenue join
SELECT P.category,SUM(Pay.amount)
FROM Products P
JOIN Order_Items OI ON P.prod_id=OI.prod_id
JOIN Orders O ON OI.order_id=O.order_id
JOIN Payments Pay ON O.order_id=Pay.order_id
GROUP BY P.category;

-- 9. High rating products
SELECT P.name,AVG(R.rating)
FROM Products P
JOIN Reviews R ON P.prod_id=R.prod_id
GROUP BY P.name
HAVING AVG(R.rating)>=4;

-- 10. Customers from same city
SELECT A.name AS Customer1,B.name AS Customer2,A.address
FROM Users A
JOIN Users B ON A.address=B.address AND A.user_id<>B.user_id;

-- ======================================================
-- 6. TRIGGERS (10)
-- ======================================================

DELIMITER //

-- 1. Reduce stock after order
CREATE TRIGGER reduce_stock_after_order
AFTER INSERT ON Order_Items
FOR EACH ROW
BEGIN
    UPDATE Products SET stock=stock-NEW.quantity WHERE prod_id=NEW.prod_id;
END //

-- 2. Increase stock on order delete
CREATE TRIGGER increase_stock_on_order_delete
AFTER DELETE ON Order_Items
FOR EACH ROW
BEGIN
    UPDATE Products SET stock=stock+OLD.quantity WHERE prod_id=OLD.prod_id;
END //

-- 3. Prevent negative stock
CREATE TRIGGER prevent_negative_stock
BEFORE INSERT ON Order_Items
FOR EACH ROW
BEGIN
    DECLARE s INT;
    SELECT stock INTO s FROM Products WHERE prod_id=NEW.prod_id;
    IF s<NEW.quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Not enough stock';
    END IF;
END //

-- 4. Update order status on payment
CREATE TRIGGER update_order_status_on_payment
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
    UPDATE Orders SET status='Delivered' WHERE order_id=NEW.order_id;
END //

-- 5. Auto-update stock on product update
CREATE TRIGGER prevent_stock_negative_update
BEFORE UPDATE ON Products
FOR EACH ROW
BEGIN
    IF NEW.stock<0 THEN
        SET NEW.stock=0;
    END IF;
END //

-- 6. Log order insert (example)
CREATE TRIGGER log_order_insert
AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
    INSERT INTO Reviews(user_id,prod_id,rating,comment) VALUES(1,1,5,'Auto review placeholder');
END //

-- 7. Update total payments (dummy example)
CREATE TRIGGER after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
    UPDATE Orders SET status='Shipped' WHERE order_id=NEW.order_id AND status='Pending';
END //

-- 8. Limit max order quantity
CREATE TRIGGER limit_order_quantity
BEFORE INSERT ON Order_Items
FOR EACH ROW
BEGIN
    IF NEW.quantity>10 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot order more than 10 units';
    END IF;
END //

-- 9. Auto-cancel old pending orders
CREATE TRIGGER auto_cancel_old_orders
BEFORE UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF OLD.status='Pending' AND DATEDIFF(CURDATE(),OLD.order_date)>30 THEN
        SET NEW.status='Cancelled';
    END IF;
END //

-- 10. Log new review insert
CREATE TRIGGER log_review_insert
AFTER INSERT ON Reviews
FOR EACH ROW
BEGIN
    UPDATE Products SET stock=stock+0; -- dummy trigger to log action
END //

DELIMITER ;

-- ======================================================
-- END OF FULL-SCALE E-COMMERCE PROJECT
-- ======================================================
