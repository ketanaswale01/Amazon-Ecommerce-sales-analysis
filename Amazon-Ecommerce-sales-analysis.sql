CREATE DATABASE IF NOT EXISTS amazon_sql_project;
USE amazon_sql_project;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL,
    state VARCHAR(80) NOT NULL,
    signup_date DATE NOT NULL
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category VARCHAR(60) NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL CHECK (selling_price >= 0),
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    order_date DATE NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    discount DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (discount BETWEEN 0 AND 100),
    order_status VARCHAR(20) NOT NULL,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);
select * from customers;
select * from products;
select * from orders;

-- Overall business performance
SELECT
COUNT(*) AS Total_Orders,
SUM(quantity) AS Total_Units,
ROUND(SUM(quantity * unit_price * (1-discount/100)),2) AS Order_Value
FROM orders;

-- Order Status
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders),2) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Monthly Sales
SELECT
	date_format(order_date,'%Y-%m') AS Month,
	COUNT(*) AS Total_Orders
FROM orders
GROUP BY Month
ORDER BY Month ;

-- Product category performance
SELECT
	p.category,
	SUM(o.quantity) AS Total_Units,
	ROUND(SUM(o.quantity*o.unit_price*(1-o.discount/100)),2) AS Order_Value
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY Order_Value DESC;

-- Top 5 Products
select 
	p.product_name,sum(o.quantity) as Total_units 
From orders o
join products p 
on o.product_id = p.product_id
group by p.product_name
order by sum(o.quantity)desc
limit 5;

    