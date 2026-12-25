Create database bikestore; 
use bikestore ; 

# Product Analysis
# which category has the highest number of Product:
SELECT
c.category_id, c.category_name, COUNT(p.product_id) AS total_products
FROM
categories as c 
JOIN
products as p 
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY total_products DESC ; 

# Which brand has the larger number of products :
SELECT
b.brand_id, b.brand_name, COUNT(p.product_id) as Total_Product
FROM
brands as b
JOIN
products as p 
ON b.brand_id = p.brand_id
GROUP BY b.brand_id, b.brand_name
ORDER BY Total_Product DESC ; 

# Average Price Distribution across Product Categories
# Min Price across categories
# Max Price across Categories

SELECT
c.category_id, 
c.category_name, 
ROUND(min(p.list_price),2) as Min_Value, 
ROUND(max(p.list_price),2) as Max_Value, 
ROUND(AVG(p.list_price),2) as Avg_Value
FROM 
categories as c
JOIN
products as p 
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY Avg_Value Desc ; 

# Inventory Analysis
# Stores holding the highest Inventory :
SELECT
s.store_id,
s.store_name,
SUM(st.quantity) as Total_qty
FROM 
stores as s
LEFT JOIN
stocks as st
ON s.store_id = st.store_id
GROUP BY s.store_id, s.store_name
ORDER BY Total_qty DESC ; 

# Which product has the lowest inventory across all stores:

SELECT
p.product_name,
SUM(s.quantity) as Total_Inventory
FROM 
products as p 
LEFT JOIN
stocks as s
ON p.product_id = s.product_id 
GROUP BY p.product_name
ORDER BY Total_Inventory ASC ; 

# Which product category has the largest inventory
SELECT
c.category_name,
sum(s.quantity) as Total_Inventory
FROM 
categories as c 
LEFT JOIN
products as p
ON c.category_id = p.category_id
JOIN
stocks as s 
ON p.product_id = s.product_id 
GROUP By c.category_name
ORDER BY Total_Inventory DESC ; 

# Best selling product by quantity:
SELECT
p.product_name,
SUM(ot.quantity) as Total_qty
FROM 
order_items as ot
JOIN 
products as p
ON p.product_id = ot.product_id
GROUP BY p.product_name
ORDER BY Total_qty DESC ; 

# which category generates the highest revenue :
select * from order_items ; 

SELECT
c.category_id, 
c.category_name,
ROUND(SUM(ot.quantity * ot.list_price * (1-ot.discount)),1) as total_revenue
FROM 
categories as c 
JOIN
products as p
ON c.category_id = p.category_id
JOIN
order_items as ot
ON p.product_id = ot.product_id 
GROUP BY c.category_id, c.category_name
ORDER BY total_revenue DESC ; 

# Which Brands generate the highest revenue : 
SELECT
b.brand_name,
ROUND(SUM(ot.quantity * ot.list_price * (1-ot.discount)),1) as total_revenue
FROM 
brands as b
JOIN 
products as p 
ON b.brand_id = p.brand_id
JOIN
order_items as ot
ON p.product_id = ot.product_id
GROUP By b.brand_name
ORDER BY total_revenue DESC ; 

# Monthly Sales :

SELECT
DATE_FORMAT(o.order_date,'%m') as order_month,
COUNT(DISTINCT o.order_id) as total_orders,
ROUND(SUM(ot.quantity * ot.list_price * (1-ot.discount)),2) as total_revenue
FROM 
orders as o
JOIN
order_items as ot
ON o.order_id = ot.order_id
GROUP BY order_month
ORDER BY order_month ASC ; 

# Customer Analysis : 
# which customer spent more value :
SELECT
c.customer_id, 
CONCAT(c.first_name," ",c.last_name) as full_name,
ROUND(SUM(ot.quantity * ot.list_price * (1-ot.discount)),2) as total_revenue
FROM 
customers as c
JOIN
orders as o
ON c.customer_id = o.customer_id
JOIN
order_items as ot
ON ot.order_id = o.order_id
GROUP BY c.customer_id, full_name
ORDER BY total_revenue DESC ; 

# Which states have the highest number of customer orders :
SELECT
c.state,
count(DISTINCT o.order_id) as total_orders
FROM 
customers as c
JOIN
orders as o
ON c.customer_id = o.customer_id
GROUP BY c.state
ORDER BY total_orders DESC ; 

# which customers places the repeated order(Loyal Customers) :
# Using Having Clause:
SELECT
c.customer_id,
CONCAT(c.first_name," " ,c.last_name) as full_name,
COUNT(o.order_id) as total_order
FROM 
customers as c 
JOIN
orders as o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, full_name
HAVING COUNT(o.order_id) > 1 
ORDER BY total_order DESC ; 

# Store and Staff performance :
# which store generates highest sales :
SELECT
s.store_id,
s.store_name,
ROUND(SUM(ot.quantity * ot.list_price * (1-ot.discount)),2) as total_revenue
FROM 
stores as s
JOIN
orders as o
ON s.store_id = o.store_id
JOIN
order_items as ot
ON o.order_id = ot.order_id
GROUP BY s.store_id, s.store_name
ORDER BY total_revenue DESC
;

# Advance Analysis :  
# which store has more loyal customers 
# find the repeate customer rate using (CTEs and JOINS) : 
WITH total_customers_cte AS
(
SELECT
s.store_id,
s.store_name,
COUNT(DISTINCT o.customer_id) as total_unique_customers
FROM 
stores as s
JOIN
orders as o
ON s.store_id = o.store_id
GROUP BY s.store_id, s.store_name
) ,
repeat_customers_cte AS (
SELECT
store_id,
COUNT(*) as repeat_customer_count
FROM
(SELECT
s.store_id,
o.customer_id
FROM 
stores as s
JOIN
orders as o
ON s.store_id = o.store_id
GROUP BY s.store_id, o.customer_id 
HAVING count(o.order_id) >1
) as t1
GROUP BY store_id
)
SELECT
t.store_id,
t.store_name,
t.total_unique_customers,
coalesce(r.repeat_customer_count,0) as repeat_customers,
ROUND((coalesce(r.repeat_customer_count,0)/t.total_unique_customers)*100,2) as repeat_rate
FROM 
total_customers_cte as t
LEFT JOIN
repeat_customers_cte as r
ON t.store_id = r.store_id
ORDER BY t.store_id ; 

# Rank top 3 best selling products in each category : 
# Use Windows Function :
With ranked_products as (
SELECT
c.category_name,
p.product_name,
ROUND(SUM(ot.quantity * ot.list_price * (1-ot.discount)),2) as total_revenue,
dense_rank() over(partition by c.category_name
			      ORDER BY sum(ot.quantity * ot.list_price * (1-ot.discount)) DESC) as product_rank
FROM 
categories as c 
JOIN
products as p 
ON c.category_id = p.category_id 
JOIN
order_items as ot
ON ot.product_id = p.product_id 
GROUP BY c.category_name, p.product_name
) 
SELECT
category_name,
product_name, total_revenue,
product_rank
FROM 
ranked_products
WHERE product_rank <=3 
;

# Which products have never been sold? : 
SELECT
p.product_id,
p.product_name
FROM 
products as p
LEFT JOIN
order_items as ot
ON p.product_id = ot.product_id 
WHERE ot.product_id is NULL
;

# Which store has the highest average order value : 
# for this instead of CTEs we will use Subquery : 

SELECT
store_id, store_name, unique_orders, total_revenue,
ROUND((total_revenue/unique_orders),2) as average_value
FROM
(SELECT
s.store_id,
s.store_name,
COUNT(DISTINCT o.order_id ) as unique_orders,
ROUND(SUM(ot.quantity * ot.list_price * (1-ot.discount)),2) as total_revenue
FROM 
stores as s
JOIN
orders as o
ON s.store_id = o.store_id
JOIN
order_items as ot
ON ot.order_id = o.order_id 
GROUP BY  s.store_id, s.store_name 
) as t1
;
