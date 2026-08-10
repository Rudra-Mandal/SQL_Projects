-- TODO C.1: Monthly report with 1.Total Revenue, 2.Number of orders, 3.Average order value, Month over month growth %, 3-month rolling average revenue.
WITH cte AS (

    SELECT
        DATE_FORMAT(orders.order_date,'%Y-%m') As ym,
        SUM(quantity * unit_price_at_purchase) AS rev,
        COUNT(DISTINCT orders.order_id) AS n_orders
    FROM orders
    JOIN order_items ON orders.order_id = order_items.order_id
    WHERE status IN ('Delivered','Shipped')
    GROUP BY ym)
SELECT
    *,
    ROUND(rev/n_orders, 2) AS average_order,
    ROUND(
    100 *
        ((rev - LAG(rev) over (ORDER BY ym)) / LAG(rev) over (ORDER BY ym))
    , 2) AS prct,
    ROUND(AVG(rev)OVER (ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS rolling_3mon_avg
FROM cte;



-- TODO C.2: At-risk VIP customers (top spend quartile, quiet 90+ days)
WITH spend AS (
    SELECT
        orders.customer_id,
        SUM(order_items.quantity * order_items.unit_price_at_purchase) AS total_spend
    FROM orders
    JOIN order_items ON orders.order_id = order_items.order_id
    WHERE status IN ('Delivered', 'Shipped')
    GROUP BY orders.customer_id
),
quartiled AS (
    SELECT
        *,
        NTILE(4) over (ORDER BY spend.total_spend DESC ) AS spend_quartile
    FROM spend
),
recent_order AS (
    SELECT
        orders.customer_id,
        MAX(orders.order_date) AS recent_order_date
    FROM orders
    GROUP BY customer_id
),
global_max AS (
    SELECT MAX(order_date) AS max_date FROM orders
)
SELECT
    quartiled.customer_id,
    quartiled.total_spend,
    recent_order.recent_order_date,
    DATEDIFF((SELECT MAX(max_date) FROM global_max), (recent_order.recent_order_date)) AS Days_after_last_order
FROM quartiled
JOIN recent_order ON quartiled.customer_id = recent_order.customer_id
WHERE quartiled.spend_quartile = 1
  AND (SELECT max_date FROM global_max) - recent_order.recent_order_date > 90
ORDER BY Days_after_last_order DESC;



-- TODO C.3: Recursive CTE shows managers’ reporting chains, total salary costs, and team revenue.
WITH RECURSIVE chain AS (
    SELECT employee_id, salary FROM employees WHERE employee_id = 2
    UNION ALL
    SELECT e.employee_id, e.salary
    FROM employees e JOIN chain ch ON e.manager_id = ch.employee_id
),
chain_reports AS (
    SELECT employee_id, salary FROM chain WHERE employee_id != 2
)
SELECT
    2 AS manager_id,
    (SELECT COUNT(*) FROM chain_reports) AS headcount,
    (SELECT SUM(salary) FROM chain_reports) AS total_salary_cost,
    (SELECT COALESCE(SUM(oi.quantity * oi.unit_price_at_purchase), 0)
       FROM orders o
       JOIN order_items oi ON oi.order_id = o.order_id
       WHERE o.employee_id IN (SELECT employee_id FROM chain_reports)
         AND o.status IN ('Delivered','Shipped')) AS team_revenue;







