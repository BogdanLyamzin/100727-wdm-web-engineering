USE northwind;

-- ROW_NUMBER - пронумеровать список
SELECT id, product_name, list_price,
ROW_NUMBER() OVER(ORDER BY list_price DESC) AS price_position
FROM products
ORDER BY price_position;

SELECT id, customer_id, order_date,
ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY order_date) AS order_by_customer_number
FROM orders
ORDER BY customer_id, order_by_customer_number;

-- RANK - проставляет ранг
SELECT id, shipping_fee,
RANK() OVER(ORDER BY shipping_fee DESC) AS shipping_rank
FROM orders
ORDER BY shipping_rank;

SELECT order_id, product_id, quantity,
RANK() OVER(PARTITION BY order_id ORDER BY quantity DESC) AS quantity_rank
FROM order_details
ORDER BY order_id, quantity_rank;

SELECT id, shipping_fee,
DENSE_RANK() OVER(ORDER BY shipping_fee DESC) AS shipping_levl
FROM orders;

SELECT id, product_name, category, list_price,
DENSE_RANK() OVER(PARTITION BY category ORDER BY list_price DESC) AS price_level
FROM products
ORDER BY category, price_level;

SELECT id, product_name, list_price,
NTILE(4) OVER(ORDER BY list_price) AS price_group
FROM products;

SELECT id, shipper_id, shipping_fee,
NTILE(3) OVER(PARTITION BY shipper_id ORDER BY shipping_fee) AS shipping_group
FROM orders
ORDER BY shipping_group, shipper_id;


SELECT id, customer_id, order_date, shipping_fee,
FIRST_VALUE(shipping_fee) OVER(PARTITION BY customer_id ORDER BY order_date
ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS first_shipping_fee
FROM orders
ORDER BY customer_id, order_date;

SELECT id, product_name, category, list_price,
FIRST_VALUE(list_price) OVER(PARTITION BY category ORDER BY list_price DESC
ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS hightest_price
FROM products
ORDER BY category, list_price DESC;

SELECT id, customer_id, order_date, shipping_fee,
LAST_VALUE(shipping_fee) OVER(PARTITION BY customer_id ORDER BY order_date
	ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_shipping_fee
FROM orders
ORDER BY customer_id, order_date;

SELECT id, product_name, category, list_price,
LAST_VALUE(list_price) OVER(PARTITION BY category ORDER BY list_price DESC
	ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS lowest_price
FROM products
ORDER BY category, list_price DESC;

SELECT id, customer_id, order_date,
NTH_VALUE(order_date, 2) OVER(PARTITION BY customer_id ORDER BY order_date
	ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS second_order_date
FROM orders
ORDER BY customer_id, order_date;

SELECT id, customer_id, order_date,
LAG(order_date) OVER(PARTITION BY customer_id ORDER BY order_date) AS previuos_order_date
FROM orders
ORDER BY customer_id, order_date;

SELECT id, customer_id, order_date,
DATEDIFF(order_date, LAG(order_date) OVER(PARTITION BY customer_id ORDER BY order_date)) AS diff_order_date
FROM orders
ORDER BY customer_id, order_date;

SELECT id, invoice_date,
DATEDIFF(invoice_date, LEAD(invoice_date) OVER(ORDER BY invoice_date)) AS diff_inovice_date
FROM invoices
ORDER BY invoice_date;