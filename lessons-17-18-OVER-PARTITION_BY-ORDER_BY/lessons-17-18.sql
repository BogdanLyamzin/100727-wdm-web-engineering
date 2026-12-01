USE northwind;

SELECT id, product_name, category, list_price FROM products WHERE category = 'Condiments';

SELECT category AS select_category, AVG(list_price) AS category_avg_list_price
FROM products 
WHERE category = 'Condiments';

SELECT category, AVG(list_price) AS category_avg_list_price
FROM products
GROUP BY category;

SELECT id, product_name, category, list_price,
AVG(list_price) OVER(PARTITION BY category) AS category_avg_list_price
FROM products
ORDER BY category;


SELECT id, product_name, list_price,
MAX(list_price) OVER() AS max_list_price,
MIN(list_price) OVER() AS min_list_price,
AVG(list_price) OVER() AS avg_list_price
FROM products
ORDER BY list_price DESC;

SELECT id, product_name, category, list_price,
AVG(list_price) OVER(PARTITION BY category) AS category_avg_list_price,
MAX(list_price) OVER(PARTITION BY category) AS category_max_list_price,
MIN(list_price) OVER(PARTITION BY category) AS category_min_list_price
FROM products
ORDER BY category;

SELECT id, employee_id, 'new' as status,
COUNT(*) OVER(PARTITION BY employee_id) AS employees_new_order_count,
COUNT(*) OVER() AS new_orders_count
FROM orders
WHERE status_id = 0
ORDER BY employees_new_order_count DESC;

/*
Задание 1. Анализ объёмов покупок
Таблица: order_details.
Компания хочет сравнить количество приобретаемых единиц товара в каждой позиции заказа 
со средним количеством.
Выведите:
- Идентификатор заказа.
- Идентификатор товара.
- Количество единиц товара.
- Среднее количество единиц товара среди всех позиций заказов.
*/
SELECT
    order_id,
    product_id,
    quantity,
    AVG(quantity) OVER () AS avg_quantity
FROM order_details;

/*
Задание 2. Анализ заказов с оплатой картой
Таблица: orders.
Необходимо проанализировать заказы, оплачиваемые банковской картой (payment_type = 'Credit Card').
Для каждого такого заказа выведите:
- Идентификатор заказа.
- Стоимость доставки.
- Общее количество заказов с этим способом оплаты.
- Максимальную стоимость доставки среди таких заказов.
*/
SELECT
    id,
    shipping_fee,
    COUNT(*) OVER () AS orders_count,
    MAX(shipping_fee) OVER () AS max_shipping_fee
FROM orders
WHERE payment_type = 'Credit Card';

/*
Задание 3. Распределение клиентов по регионам
Таблица: customers.
Компания планирует распределить менеджеров по регионам. 
Для каждого клиента необходимо знать, сколько всего клиентов находится в его штате.
Выведите:
- Название компании клиента.
- Город.
- Штат.
- Количество клиентов в этом штате.
*/
SELECT
    company,
    city,
    state_province,
    COUNT(*) OVER (
        PARTITION BY state_province
    ) AS customers_count
FROM customers;

/*
Задание 4. Анализ стоимости доставки
Таблица: orders.
Отдел логистики хочет сравнить стоимость доставки каждого заказа со средней стоимостью доставки 
в соответствующий город и со средней стоимостью доставки по всем заказам.
Выведите:
- Идентификатор заказа.
- Город доставки.
- Стоимость доставки заказа.
- Среднюю стоимость доставки в этот город.
- Среднюю стоимость доставки по всем заказам.
*/
SELECT
    id,
    ship_city,
    shipping_fee,
    AVG(shipping_fee) OVER (
        PARTITION BY ship_city
    ) AS avg_city_shipping,
    AVG(shipping_fee) OVER () AS avg_shipping
FROM orders;


SELECT id, ship_city, shipping_fee,
AVG(shipping_fee) OVER(PARTITION BY ship_city) AS avg_shipping_by_city,
shipping_fee - AVG(shipping_fee) OVER(PARTITION BY ship_city) AS diff_avg_shipping_by_city
FROM orders;

SELECT purchase_order_id, product_id, unit_cost,
unit_cost - MIN(unit_cost) OVER(PARTITION BY product_id) AS product_overpayment,
(unit_cost - MIN(unit_cost) OVER(PARTITION BY product_id)) / unit_cost * 100 AS product_overpayment_percent
FROM purchase_order_details
ORDER BY product_id;

SELECT order_id, product_id, quantity, unit_price,
quantity * unit_price AS total_position_cost,
SUM(quantity * unit_price) OVER(PARTITION BY order_id) AS total_order_cost,
(quantity * unit_price) / SUM(quantity * unit_price) OVER(PARTITION BY order_id) * 100 AS position_percent_cost
FROM order_details
ORDER BY order_id;


/*
Задание 5. Анализ предоставленных скидок
Таблица: order_details.
Отдел продаж хочет сравнить скидку, предоставленную покупателю, с максимальной скидкой, 
которую компания предоставляла на этот же товар.
Выведите:
- Идентификатор заказа.
- Идентификатор товара.
- Предоставленную скидку в процентах.
- Максимальную скидку на этот товар в процентах.
- Разницу между максимальной и предоставленной скидкой в процентных пунктах.
*/
SELECT
    order_id,
    product_id,
    discount * 100 AS discount_percent,
    MAX(discount) OVER (
        PARTITION BY product_id
    ) * 100 AS max_discount,
    (
        MAX(discount) OVER (PARTITION BY product_id)
        - discount
    ) * 100 AS difference
FROM order_details;

/*
Задание 6. Анализ расходов на доставку
Таблица: orders.
Отдел логистики хочет определить, какую долю общих расходов на доставку составляет доставка 
каждого заказа. Это позволит выявить заказы, на которые приходится значительная часть расходов.
Выведите:
- Идентификатор заказа.
- Город доставки.
- Стоимость доставки.
- Долю стоимости доставки заказа от общей стоимости доставки всех заказов в процентах.
*/
SELECT
    id,
    ship_city,
    shipping_fee,
    shipping_fee / SUM(shipping_fee) OVER ()
        * 100 AS shipping_percent
FROM orders;

/*
Задание 7. Потенциальная экономия при закупке товаров
Таблица: purchase_order_details.
Отдел закупок хочет узнать, сколько денег компания могла бы сэкономить на каждой 
закупленной партии товара, если бы приобрела её по минимальной закупочной цене 
этого товара за всю историю закупок.
Выведите:
- Идентификатор закупки.
- Идентификатор товара.
- Количество закупленных единиц товара.
- Закупочную цену за единицу.
- Потенциальную экономию на всей партии.
*/
SELECT
    purchase_order_id,
    product_id,
    quantity,
    unit_cost,
    (
        unit_cost - MIN(unit_cost) OVER (
            PARTITION BY product_id
        )
    ) * quantity AS potential_savings
FROM purchase_order_details;

SELECT id, order_date, shipping_fee,
SUM(shipping_fee) OVER(ORDER BY order_date) AS cumulative_shipping_fee
FROM orders
ORDER BY order_date, id;

SELECT id, order_date,
COUNT(*) OVER(ORDER BY order_date) AS cumulative_orders
FROM orders
ORDER BY order_date;

SELECT id, order_date, shipping_fee,
AVG(shipping_fee) OVER(ORDER BY order_date) AS running_avg_shipping_fee
FROM orders
ORDER BY order_date, id;

SELECT id, customer_id, order_date,
COUNT(*) OVER(PARTITION BY customer_id ORDER BY order_date) AS cumulative_customer_orders
FROM orders
ORDER BY customer_id, order_date;

SELECT id, ship_city, shipping_fee,
AVG(shipping_fee) OVER(PARTITION BY ship_city ORDER BY order_date) AS running_avg_shipping_fee_by_city
FROM orders
ORDER BY ship_city, order_date;