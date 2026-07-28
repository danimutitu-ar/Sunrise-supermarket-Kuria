---- Sunlight super market----
----performance analysis----

--- create schema----


create schema sunrise;

set search_path to sunrise;

----- create table -CUSTOMERS-----

CREATE TABLE customers(
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(80) NOT NULL,
    email VARCHAR(100),
     phone CHAR(10) UNIQUE,
    location VARCHAR(50)
);

INSERT INTO customers(full_name,email, phone, location)
VALUES
('Grace Wambui','grace.wambui@gmail.com', '0711223344', 'Nairobi'),
('Kevin Mutiso','kevin.mutiso@gmail.com' , '0722334455', 'Nakuru'),
('Faith Chebet', 'Faith.chebet@gmail.com', '0733445566', 'Eldoret'),
('Ibrahim Noor', 'ibrahim.noor@gmail.com', '0744556677', 'Mombasa');

select * from customers;

-----Create table --- PRODUCTS-------


CREATE TABLE products (
    product_id   SERIAL PRIMARY KEY,
    product_name VARCHAR(50),
    category     VARCHAR(100),
    unit_price   NUMERIC(8,2),
    stock        INT
);

INSERT INTO products (product_name, category, unit_price, stock)
VALUES
    ('Maize Flour 2kg', 'Groceries', 180.00, 50),
    ('Cooking Oil 1L', 'Groceries', 320.00, 30),
    ('Bathing Soap', 'Toiletries', 85.00, 100),
    ('Notebook A4', 'Stationery', 60.00, 200);

SELECT * FROM products;

----------------create table --- ORDERS-----

CREATE TABLE orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date  DATE,
    status      VARCHAR(20)
);

INSERT INTO orders (customer_id, order_date, status)
VALUES
    (1, '2024-03-01', 'Delivered'),
    (2, '2024-03-02', 'Pending'),
    (1, '2024-03-03', 'Delivered'),
    (3, '2024-03-04', 'Cancelled');

select * from orders;


-------------Create Table ---- ORDERS ITEMS-----------


CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      INT REFERENCES orders(order_id),
    product_id    INT REFERENCES products(product_id),
    quantity      INT
);

INSERT INTO order_items (order_id, product_id, quantity)
VALUES
    (1, 1, 2),
    (1, 3, 1),
    (2, 2, 1),
    (3, 4, 5);

SELECT * FROM order_items;


========== ALTERING-tables  ============


-------Rename STOCK to stock_quantity-----
----alter table--products-----

alter table products 
rename column stock to stock_quantity;

select * from products p ;


---adding column to ---LOYALTY POINTS to customers table----
--- int rep whole numbers--- while 'default 0' applies to existing rows ----

alter table customers 
add column loyalty_points int default 0;

select * from customers c ;

----changing product name to allow longer names--- appply VARCHAR ---

alter table products 
alter column product_name TYPE VARCHAR(150);

select  * from products p ;


================INSERTING & CHANGING data==================

----UPDATING ORDER ITEM 2 TO 'DELIVERED---------'
---- using where 'order_id = 2'--- to avoid duplication to other rows in the table---

update orders o 
set status = 'Delivered'
where order_id = 2;

select  * from  orders o ;


----DELETING order 'order_id 4'------
---checking wherether it has effects on order_items-----

select * from  order_items oi where order_id = 4;

----shows no effect as nor rows are found in order_items----  continue to delete---

delete from orders 
where order_id = 4;

select * from orders o ;


---========FILTERING AND OPERATORS====================================

---- Show product priced above 100---------

select *
from products
where unit_price >100
order by product_name asc;

---- Shoe customers not based in Nairobi--------
----- selecting from customer table--------

select * 
from customers c 
where not c."location" = 'Nairobi';


---- shoe every product priced between 60 and 200, inclusive---------
---- selecting from product table---------- Using Between to show range and 'AND' to show both conditons---

select * 
from products p 
where p.unit_price between 60 and 200
order by p.unit_price asc;

------- customers living in Nairobi, Nakuru, or  Mombasa -----
------ Using 'IN'- helps to values that match condition--------Using customers table--- 'location'

select *
from customers c 
where c."location" in ('Nairobi', 'Nakuru', 'Mombasa');

---- Every product whose name contains oil, --- Uing 'like'----------
----We use 'Product table'-------
--Like- to search for pattern --- while % (wild card),-- meaning characters before, within, or after oil---------

select *
from products p 
where p.product_name like '%Oil%';

----- Extracting orders ---'still pending'--- sort by order date---earliest first-----
----Tbale to be used = Order table------ Columns to focus ( status and order date)----
---ASC sorts in ascending order  to show 'Earliest first condition'----

select *
from orders o 
where o.status = 'Pending'
order by  o.order_date ;

----- most expensive products, using ORDER BY and LIMIT----
---Solving this by sorting price in DESC and 'limit' to '2'-----

select *
from products p 
order by p.unit_price desc
limit 2;

---================================ Part 4 — Grouping & Aggregates (quick review)==============---

----  Count how many orders each customer_id has placed (GROUP BY customer_id)---------
-----we use 'count' to show no. of orders of each customer-----
--- selecting column 'customer_id as oue foucs area--------
----SUM - to add up all order per customer-----
----from order table---------
----- Join- 'order items table' to extract quantity purchased per order_id-----
---- ON to show relation between tables ---order_in in order table matches 'orderr_in' in ordrr_items table---
-----GROUP BY -- show orders belonging to same customers-----
---- AS renaming the column---- of focus--


SELECT o.customer_id,
       SUM(oi.quantity) AS total_quantity
FROM Orders o
JOIN Order_Items oi
ON o.order_id = oi.order_id
GROUP BY o.customer_id;

--- confirming code----
select  * from order_items oi ;
select * from orders o ;


-----using HAVING, show only the customer_id values that have placed more than 1 order----------
---count()-- counts order placed by each customer---
--- Having count() filters the grouped results meeting the condition >1---

SELECT customer_id,
       COUNT(order_id) AS total_orders
FROM Orders
GROUP BY customer_id
HAVING COUNT(order_id) > 1;


---=================== PART 5 -  JOINS===========================------------

--------USING INNER JOIN - COMBINES ROWS FROM TWO TABLES BASED ON MATCHING CONDITION - 
--- KEEPS ROWS WHERE A MACTH EXISTS ON BOTH SIDES---------------
---- Extracting cusotmers with orders --- show customers full name, order id and status=---
--- tables - customer and order tables---
--customer table has more infor so we start with it---- get order_id and status from the order table---
---columns to focus -- customer name, order_id and status---


select c.full_name , order_id, status 
from customers c 
inner join orders o on c.customer_id = o.customer_id ;


---LEFT JOIN orders with order_items so that every order shows up — even ones with no items-----
----Using LEFT JOIN --- KEEPS ALL ROWS FROM LEFT TABLE (ORDER) + ALL MATCHES FROM THE RIGHT TABLE (ORDER_ITEMS)---
---Tables of focus - order & order_items-------
--- What you'd notice about order_id 4? - RETRUNS 'NULL' as not match is found in the order items table - No child row--



select o.order_id , o.status , oi.product_id , oi.order_item_id , oi.quantity 
from orders o 
left join order_items oi on o.order_id = oi.order_id ;

--- JOIN order_items with products to show, for every order item, the product_name and quantity together.--
--- Tables - order items & products---
--- columns - order_item_id, product_name, quantity----
---- start from order items table and join products---

select oi.order_item_id , product_name, quantity
from order_items oi 
join products p  on oi.product_id = p.product_id ;


---Challenge — join all four tables together (customers → orders → order_items → products) ---
----produce one row per item ordered, showing: full_name, order_id, product_name, quantity.-----
--- several joins required---
---1. customers join with orders: c.customer_id = o.customer_id links each customer to the orders they placed--
---2. orders JOIN order_items: o.order_id = oi.order_id breaks each order down into its individual line items.---
---3. order_items JOIN products: oi.product_id = p.product_id resolves each line item's product_id into the actual product_name---

SELECT c. full_name, o.order_id, p.product_name, oi.quantity   
	FROM customers c
		JOIN orders o ON c.customer_id = o.customer_id
		JOIN order_items oi ON o.order_id = oi.order_id
		JOIN products p ON oi.product_id = p.product_id;

---Challenge — using your 4-table JOIN------------ 
-----add a GROUP BY to show total quantity ordered per product_name across all customers-------
--SUM(oi.quantity) adds up the quantity across all those collapsed rows ----


SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_quantity_ordered
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_quantity_ordered DESC;


select* from customers c ;
select *from orders o ;
select * from order_items oi ;

