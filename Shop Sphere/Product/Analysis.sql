-- ----------------------------------------------------
-- Situational problem solving.
-- ----------------------------------------------------


-- Wishlist feature added; design tables for wishlists and wishlist items.
CREATE TABLE IF NOT EXISTS wishlist(
    wishlist_id INTEGER AUTO_INCREMENT PRIMARY KEY ,
    customer_id INT REFERENCES customers(customer_id),
    created_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS wishlist_items(
    wishlist_items_id INTEGER AUTO_INCREMENT PRIMARY KEY ,
    wishlist_id INTEGER REFERENCES wishlist(wishlist_id),
    product_id INTEGER REFERENCES products(product_id),
    added_at TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE (wishlist_id, product_id)
);


-- Marketing requests a referral_source column on customers, restricted to specific values and defaulting to ‘Unknown’.
ALTER TABLE customers
Add COLUMN referral_source ENUM('Search','Social','Referral','Ads','Organic','Unknown') DEFAULT 'Unknown';


-- Sales requires line-item discounts; add discount_percent column to order_items with CHECK constraint.
ALTER TABLE order_items
ADD COLUMN discount_percent DECIMAL(4,2) CHECK ( discount_percent BETWEEN 0 AND 100) DEFAULT 0;


-- Add a delivery_date column to orders and a CHECK constraint ensuring it’s not earlier than order_date.
ALTER TABLE orders
ADD COLUMN delivery_date DATE ;

ALTER TABLE orders
Add CONSTRAINT check_order_date CHECK ( delivery_date IS NULL OR delivery_date >= order_date);


-- New Sales Rep, Jordan Ames, starts today at $61,000.
INSERT INTO employees(full_name, email, job_title, department, manager_id, hire_date, salary)
VALUES ('Jordan Ames', 'jordan.ames@shopsphere.com', 'Sales Rep', 'Sales', 5, CURRENT_DATE, 61000 );


-- Marketing collected 5 new customer leads from a trade-show signup sheet.
 INSERT INTO customers (full_name, email, country, signup_date, loyalty_tier) VALUES
('Priya Kapor',  'priya.kapoor@example.com',  'India',     CURRENT_DATE, 'Bronze'),
('Sam O''Brien',  'sam.obrien@example.com',    'Ireland',   CURRENT_DATE, 'Bronze'),
('Mei Lin',       'mei.lin@example.com',       'Singapore', CURRENT_DATE, 'Bronze'),
('Carlos Rivas',  'carlos.rivas@example.com',  'Mexico',    CURRENT_DATE, 'Bronze'),
('Anna Kowalski','anna.kowalczyk@example.com','Poland',    CURRENT_DATE, 'Bronze');


-- Finance approved a 6% raise for employees hired before 2021-01-01.
 UPDATE employees
 SET salary = salary + (salary * 0.06)
 WHERE department = 'Sales' AND hire_date < '2021-01-01';


-- Update ‘Pending’ orders older than 90 days to ‘Canceled’.
UPDATE orders
SET status = 'Cancelled'
WHERE status = 'Pending'
  AND order_date < (SELECT * FROM (SELECT MAX(order_date) FROM orders) AS t) - INTERVAL 90 DAY;


-- Reprice stale category products by 15% if they haven’t appeared in an order.
UPDATE products
SET unit_price = unit_price - ROUND(unit_price * 0.15, 2)
WHERE is_active = 1
AND NOT EXISTS(
    SELECT *
    FROM order_items
    WHERE products.product_id = order_items.product_id
);


-- Customer #41 requested account deletion; delete their row.
DELETE FROM customers
WHERE customer_id = 41;


-- Request for order roster with customer, date, status, and sales rep info.
SELECT
    order_id,
    customers.full_name,
    orders.order_date,
    orders.status,
    (SELECT full_name FROM employees WHERE orders.employee_id = employees.employee_id) AS Rep
FROM orders
JOIN customers ON orders.customer_id = customers.customer_id
ORDER BY order_date;


-- Request for a list of all products, including those with zero sales.
SELECT DISTINCT
    products.product_id,
    products.product_name,
    category_id,
    COALESCE(SUM(order_items.quantity) OVER (PARTITION BY order_items.product_id, category_id), 0) As Total_sales
FROM products
LEFT JOIN order_items ON products.product_id = order_items.product_id
ORDER BY Total_sales;


-- List all ‘Sales Rep’ employees and their order count, including those with zero orders.
SELECT DISTINCT

    employees.employee_id,
    employees.full_name,
    COUNT(orders.order_id) OVER (PARTITION BY orders.employee_id) AS Total_orders
FROM employees
LEFT JOIN orders ON employees.employee_id = orders.employee_id;


-- Finance is concerned about potential mismatches between orders and payments.
-- A single query is needed to identify orders without matching payments and payments without matching orders.
SELECT o.order_id, p.payment_id, 'Order with no payment' AS issue
FROM orders o
LEFT JOIN payments p ON p.order_id = o.order_id
WHERE p.payment_id IS NULL
UNION ALL
SELECT o.order_id, p.payment_id, 'Payment with no order' AS issue
FROM payments p
LEFT JOIN orders o ON o.order_id = p.order_id
WHERE o.order_id IS NULL;


-- Marketing needs a CROSS JOIN of active products and countries for ad campaign brainstorming.
SELECT p.product_name, c.shipping_country
FROM products p
CROSS JOIN (SELECT DISTINCT shipping_country FROM orders) c
WHERE p.is_active = TRUE
ORDER BY c.shipping_country, p.product_name;


-- Two queries, A and B, are compared to determine which correctly lists customers and their delivered orders.
-- A
SELECT
    customers.customer_id,
    customers.full_name,
    orders.order_id,
    status
FROM customers
LEFT JOIN orders on customers.customer_id = orders.customer_id
AND status = 'Delivered';

-- B
SELECT
    customers.customer_id,
    customers.full_name,
    orders.order_id,
    status
FROM customers
LEFT JOIN orders on customers.customer_id = orders.customer_id
WHERE status = 'Delivered'
order by customer_id;


-- IT needs a combined list of all email addresses for a mailing-list migration.
WITH T AS (
    SELECT
    customers.full_name,
    customers.email
    FROM customers

    UNION

    SELECT
        employees.full_name,
        employees.email
    FROM employees
)
SELECT DISTINCT
    *
FROM T;


-- Identify customers who purchased from both Electronics and Sports & Outdoors categories for a “gadgets + gear” bundle promotion.
SELECT
    orders.customer_id
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
JOIN products ON order_items.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
WHERE categories.category_id = 1 OR parent_category_id = 1
INTERSECT
SELECT
    orders.customer_id
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
JOIN products ON order_items.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
WHERE categories.category_id = 1 OR parent_category_id = 1;


-- Identify customers who bought electronics but not home & kitchen items for a targeted campaign.
SELECT
    orders.customer_id
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
JOIN products ON order_items.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
WHERE categories.category_id = 1 OR parent_category_id = 1
EXCEPT
SELECT
    orders.customer_id
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
JOIN products ON order_items.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
WHERE products.category_id = 5 OR  parent_category_id = 5;


-- Build a customer activity feed timeline with order and review dates, using a set operator to retain duplicate dates.
SELECT customer_id, order_date AS event_date, 'order' AS event_type
FROM orders
UNION ALL
SELECT customer_id, review_date AS event_date, 'review' AS event_type
FROM reviews
ORDER BY customer_id, event_date;


-- Identify the top-selling product by total revenue.
SELECT
    product_id,
    total_sales
FROM
(SELECT
    product_id,
    SUM(quantity * unit_price_at_purchase) as total_sales
FROM order_items
GROUP BY product_id) AS t
ORDER BY total_sales DESC
LIMIT 1);


-- Find customers who ordered laptops.
SELECT DISTINCT
    orders.customer_id,
    full_name,
    category_name
FROM customers
JOIN orders ON customers.customer_id = orders.customer_id
JOIN order_items ON orders.order_id = order_items.order_id
JOIN products ON order_items.product_id = products.product_id
JOIN categories ON products.category_id = categories.category_id
WHERE category_name IN ('Laptops')
ORDER BY customer_id;


-- Identify customers who haven’t left reviews using NOT EXISTS.
SELECT
    customers.customer_id,
    customers.full_name
FROM customers
WHERE NOT EXISTS(
    SELECT
        *
    FROM reviews WHERE reviews.customer_id = customers.customer_id
);


-- Find smartphones priced higher than at least one (> ANY) or every (> ALL) Audio product, then compare the two result sets.
SELECT
    products.product_id,
    product_name,
    products.unit_price
FROM products
JOIN categories ON products.category_id = categories.category_id
WHERE products.category_id = 3 OR category_name IN ('Smartphones') OR parent_category_id = 3
AND unit_price > ANY (
    SELECT
        unit_price
    FROM products
    JOIN categories ON products.category_id = categories.category_id
    WHERE products.category_id = 4 OR category_name IN ('Audio') OR parent_category_id = 4
    );


SELECT
    products.product_id,
    product_name,
    products.unit_price
FROM products
JOIN categories ON products.category_id = categories.category_id
WHERE products.category_id = 3 OR category_name IN ('Smartphones') OR parent_category_id = 3
AND unit_price > ALL (
    SELECT
        unit_price
    FROM products
    JOIN categories ON products.category_id = categories.category_id
    WHERE products.category_id = 4 OR category_name IN ('Audio') OR parent_category_id = 4
    );


-- Compare order values to customer averages using a correlated subquery.
SELECT
    orders.customer_id,
    order_date,
    order_items.order_id,
    (order_items.unit_price_at_purchase * order_items.quantity) AS buy_value,
    ROUND(AVG(unit_price_at_purchase * quantity) OVER (PARTITION BY customer_id), 2) AS Average_buy
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id;


-- Requests a multistep revenue report using CTES, aggregating revenue per product and category.
WITH Product_revenue AS (SELECT order_items.product_id,
                  products.category_id,
                  SUM(order_items.unit_price_at_purchase * order_items.quantity) AS Total_sales
           FROM order_items
                    JOIN products ON products.product_id = order_items.product_id
                    JOIN categories ON products.category_id = categories.category_id
           GROUP BY product_id, products.category_id)
,
Category_revenue AS (
    SELECT
        categories.category_id,
        category_name,
        sum(Total_sales) AS total_sales
    FROM Product_revenue
    JOIN categories ON Product_revenue.category_id = categories.category_id
    GROUP BY Product_revenue.category_id, category_name
)

SELECT
    *
FROM Category_revenue
WHERE total_sales > 10000
ORDER BY total_sales DESC;



-- HR requires a full org chart under Derek Osei, including all reporting levels.
WITH RECURSIVE emp_tree AS (

                            SELECT employees.employee_id,
                                   employees.full_name,
                                   employees.manager_id,
                                   1 AS level
                            FROM employees
                            WHERE manager_id IS NULL

                            UNION ALL

                            SELECT employees.employee_id,
                                   employees.full_name,
                                   employees.manager_id,
                                   level + 1
                            FROM employees
                            JOIN emp_tree ON emp_tree.employee_id = employees.manager_id

)
SELECT
    *
FROM emp_tree;


-- Extend Calculate total headcount for managers’ reporting chains.
WITH RECURSIVE emp_tree AS (

                            SELECT employees.employee_id,
                                   employees.full_name,
                                   employees.manager_id,
                                   employees.salary,
                                   1 AS level
                            FROM employees
                            WHERE manager_id IS NULL

                            UNION ALL

                            SELECT employees.employee_id,
                                   employees.full_name,
                                   employees.manager_id,
                                   employees.salary,
                                   level + 1
                            FROM employees
                            JOIN emp_tree ON emp_tree.employee_id = employees.manager_id
)
SELECT
    COALESCE(manager_id, 0) AS managerID,
    COUNT(manager_id) AS total_emp,
    SUM(salary) AS tot_salary
FROM emp_tree
GROUP BY manager_id;


-- Website team requests breadcrumb paths for all categories, using a recursive CTE for concatenation.
WITH RECURSIVE category_tree AS (
    SELECT
        categories.category_id,
        categories.category_name,
        parent_category_id,
        CAST(category_name AS CHAR(1000)) AS path
    FROM categories
    WHERE parent_category_id IS NULL

    UNION ALL

    SELECT
        c.category_id,
        c.category_name,
        ct.parent_category_id,
        CONCAT(ct.path, ' > ', c.category_name) as path
    FROM categories c
    JOIN category_tree ct ON c.parent_category_id = ct.category_id
)
SELECT
    category_id,
    path
FROM category_tree
ORDER BY path;


-- Calculate monthly revenue, use LAG() to get the previous month’s revenue, then calculate the month-over-month percentage growth.
WITH cte AS (
SELECT
    DATE_FORMAT(orders.order_date , '%Y-%m') as 'year_month',
    DATE_FORMAT(order_date, '%Y-%M') AS month,
    SUM(unit_price_at_purchase * quantity) AS Revenue
FROM orders
JOIN order_items ON orders.order_id = order_items.order_id
WHERE status IN ('Delivered', 'Shipped')
GROUP BY `year_month`, month)
SELECT
    month,
    Revenue,
    COALESCE(LAG(Revenue) over (ORDER BY `year_month`), 0) AS Prev_mon_rev,
    COALESCE(ROUND( 100 *
           ((Revenue - LAG(Revenue) over (ORDER BY `year_month`))
                / LAG(Revenue) over (ORDER BY `year_month`))
        , 2), 0)
        as prc_vary
FROM cte;


-- Calculate the number of days between each customer’s orders using LAG() partitioned by customer and ordered by order_date.
WITH cte AS (
            SELECT orders.customer_id,
                    orders.order_date
             FROM orders
             ORDER BY customer_id, order_date
            )
SELECT
    customer_id,
    order_date,
    COALESCE(LAG(order_date) over (PARTITION BY customer_id ORDER BY order_date), order_date) AS previous_order,
    CONCAT(DATEDIFF(
            order_date,
            COALESCE(LAG(order_date) over (PARTITION BY customer_id ORDER BY order_date), order_date)
    ), ' Days') AS frequency
FROM cte;


-- Find each customer’s most recent order.
WITH cte AS (
    SELECT
        customer_id,
        order_date,
        order_id,
        status,
        ROW_NUMBER() over (PARTITION BY customer_id ORDER BY order_date DESC ) rec
    FROM orders
ORDER BY customer_id, order_date DESC)
SELECT
    customer_id,
    order_id,
    cte.order_date,
    status
FROM cte
WHERE rec = 1;


-- Rank products by reviews, using RANK() and DENSE_RANK(), and identify category tie discrepancies.
WITH review_counts AS (
    SELECT
        p.category_id,
        p.product_id,
        p.product_name,
        COUNT(r.review_id) AS n_reviews
    FROM products p
    LEFT JOIN reviews r ON r.product_id = p.product_id
    GROUP BY p.category_id, p.product_id, p.product_name
)
SELECT
    category_id,
    product_name,
    n_reviews,
    RANK() OVER (PARTITION BY category_id ORDER BY n_reviews DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY category_id ORDER BY n_reviews DESC) AS dense_rnk
FROM review_counts
ORDER BY category_id, n_reviews DESC;


-- Customers will be divided into four equal groups based on total lifetime spend, with the top quartile receiving a loyalty perk.
WITH cte AS (
    SELECT
        orders.customer_id,
        SUM(order_items.unit_price_at_purchase * order_items.quantity) AS sales
    FROM orders
    JOIN order_items ON orders.order_id = order_items.order_id
    WHERE status IN ('Delivered', 'Shipped')
    GROUP BY orders.customer_id
    )
SELECT
    *,
    NTILE(4) over () rnk
FROM cte
ORDER BY sales DESC;


-- Compute a trailing 3-month moving average of monthly revenue using SUM/AVG with OVER.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS ym,
           SUM(oi.quantity * oi.unit_price_at_purchase) AS revenue
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered','Shipped')
    GROUP BY ym
)
SELECT ym, revenue,
       ROUND(AVG(revenue) OVER (
           ORDER BY ym ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS rolling_3mo_avg_revenue
FROM monthly ORDER BY ym;

-- Monthly revenue and cumulative totals for the year.
WITH monthly AS (
    SELECT
        YEAR(o.order_date) AS yr,
        DATE_FORMAT(o.order_date, '%Y-%m') AS ym,
        SUM(oi.quantity * oi.unit_price_at_purchase) AS revenue
    FROM orders AS o
    JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY yr, ym
)
SELECT
    yr,
    ym,
    revenue,
    SUM(revenue) OVER (
        PARTITION BY yr
        ORDER BY ym
    ) AS cumulative_ytd_revenue
FROM monthly
ORDER BY ym;


-- Finance requires the top 3 highest-spending customers per country, based on delivered/shipped orders only.
WITH spend AS (
    SELECT o.customer_id, c.country,
           SUM(oi.quantity * oi.unit_price_at_purchase) AS total_spend
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered','Shipped')
    GROUP BY o.customer_id, c.country
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY country ORDER BY total_spend DESC) AS rnk
    FROM spend
)
SELECT country, customer_id, total_spend, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY country, rnk;


