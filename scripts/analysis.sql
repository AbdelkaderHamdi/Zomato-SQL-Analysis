-- Problem 1: Top 5 most frequently ordered dishes by customer 'Arjun Mehta' in the last year
WITH customer_orders AS (
    SELECT c.customer_name, o.order_item, COUNT(o.order_id) AS order_count,
           DENSE_RANK() OVER (ORDER BY COUNT(o.order_id) DESC) AS rank
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_date >= CURRENT_DATE - INTERVAL '1 year'
      AND c.customer_name = 'Arjun Mehta'
    GROUP BY c.customer_name, o.order_item
)
SELECT customer_name, order_item, order_count
FROM customer_orders
WHERE rank <= 5;


-- Problem 2: Popular 2-hour time slot for orders
WITH time_slots AS (
    SELECT order_time,
           FLOOR(EXTRACT(HOUR FROM order_time) / 2) * 2 AS start_hour,
           (FLOOR(EXTRACT(HOUR FROM order_time) / 2) * 2) + 2 AS end_hour
    FROM orders
)
SELECT CONCAT(start_hour, '-', end_hour) AS time_slot, COUNT(*) AS total_orders
FROM time_slots
GROUP BY start_hour, end_hour
ORDER BY total_orders DESC;


-- Problem 3: Average Order Value (AOV) for customers with more than 750 orders
SELECT c.customer_name, AVG(o.total_amount) AS aov
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 750;


-- Problem 4: Customers who have spent more than 100,000 INR
SELECT c.customer_name, SUM(o.total_amount) AS total_spend
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.total_amount) > 100000;


-- Problem 5: Orders that are placed but not delivered (per restaurant)
SELECT r.restaurant_name, r.city, COUNT(o.order_id) AS not_delivered_orders
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
LEFT JOIN deliveries d ON o.order_id = d.order_id
WHERE d.delivery_id IS NULL
GROUP BY r.restaurant_name, r.city;


-- Problem 6: Restaurant revenue ranking within their city for the last year
WITH restaurant_revenue AS (
    SELECT r.city, r.restaurant_name, SUM(o.total_amount) AS revenue
    FROM orders o
    JOIN restaurants r ON o.restaurant_id = r.restaurant_id
    WHERE o.order_date >= CURRENT_DATE - INTERVAL '1 year'
    GROUP BY r.city, r.restaurant_name
),
ranked_restaurants AS (
    SELECT city, restaurant_name, revenue,
           RANK() OVER (PARTITION BY city ORDER BY revenue DESC) AS rank
    FROM restaurant_revenue
)
SELECT city, restaurant_name, revenue, rank
FROM ranked_restaurants
ORDER BY city, rank;


-- Problem 7: Most popular dish in each city
WITH dish_popularity AS (
    SELECT r.city, o.order_item, COUNT(o.order_id) AS total_orders,
           RANK() OVER (PARTITION BY r.city ORDER BY COUNT(o.order_id) DESC) AS rank
    FROM orders o
    JOIN restaurants r ON o.restaurant_id = r.restaurant_id
    GROUP BY r.city, o.order_item
)
SELECT city, order_item, total_orders
FROM dish_popularity
WHERE rank = 1;


-- Problem 8: Customers who ordered in 2023 but not in 2024
SELECT DISTINCT c.customer_id, c.customer_name
FROM customers c
WHERE c.customer_id IN (SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2023)
  AND c.customer_id NOT IN (SELECT customer_id FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2024);


-- Problem 9: Order cancellation rate per restaurant (2023 vs 2024) - Simplified example for 2023
WITH cancellation_rate_2023 AS (
    SELECT o.restaurant_id,
           COUNT(o.order_id) AS total_orders,
           COUNT(CASE WHEN d.delivery_status IS NULL OR d.delivery_status != 'Delivered' THEN 1 END) AS cancelled_orders
    FROM orders o
    LEFT JOIN deliveries d ON o.order_id = d.order_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 2023
    GROUP BY o.restaurant_id
)
SELECT restaurant_id,
       total_orders,
       cancelled_orders,
       ROUND((cancelled_orders::NUMERIC / NULLIF(total_orders, 0)) * 100, 2) AS cancellation_rate
FROM cancellation_rate_2023;


-- Problem 10: Each rider's average delivery time (in minutes)
WITH rider_delivery_times AS (
    SELECT d.rider_id,
           EXTRACT(EPOCH FROM (d.delivery_time - o.order_time)) / 60 AS delivery_minutes
    FROM deliveries d
    JOIN orders o ON d.order_id = o.order_id
    WHERE d.delivery_status = 'Delivered'
)
SELECT rider_id, AVG(delivery_minutes) AS avg_delivery_time_minutes
FROM rider_delivery_times
GROUP BY rider_id;

-- Problem 11: Monthly sales growth ratio for each restaurant
with growth_ratio as (
    SELECT
    o.restaurant_id,
    TO_CHAR(o.order_date, 'mm-yy') as month,
    COUNT (o.order_id) as cnt_orders,
    LAG (COUNT (o.order_id), 1) OVER (PARTITION BY o.restaurant_id ORDER BY TO CHAR(o.order_date, 'mm-yy')) as prev_month_orders 
FROM orders as o JOIN deliveries as d
    ON o.order_id=d.order_id
    WHERE d.delivery_status = 'Delivered'
    GROUP BY 1, 2
    ORDER BY 1, 2
    )
SELECT 
    restaurant_id,
    month,
    prev_month_orders,
    cnt_orders,
    ROUND((cnt_orders::numeric - prev_month_orders::numeric)/prev_month_orders::numeric * 100 , 2) as growth_ratio 
FROM growth_ratio


-- Problem 12: Customer segmentation (Gold/Silver) based on total spending vs AOV
WITH customer_totals AS (
    SELECT customer_id, SUM(total_amount) AS total_spend
    FROM orders
    GROUP BY customer_id
),
aov AS (
    SELECT AVG(total_amount) AS avg_order_value FROM orders
)
SELECT customer_id,
       total_spend,
       CASE WHEN total_spend > (SELECT avg_order_value FROM aov) THEN 'Gold' ELSE 'Silver' END AS customer_segment
FROM customer_totals;

-- Problem 13: Rider's total monthly earning (8% of order amount)
SELECT d.rider_id, TO_CHAR(o.order_date, 'MM-YYYY') AS month,
       SUM(o.total_amount) AS total_revenue,
       SUM(o.total_amount) * 0.08 AS rider_earning
FROM orders o
JOIN deliveries d ON o.order_id = d.order_id
GROUP BY d.rider_id, month
ORDER BY d.rider_id, month;

-- Problem 14: Rider rating analysis (5-star, 4-star, 3-star based on delivery time)
SELECT 
    rider_id , 
    stars, 
    count(*) as total_stars
    FROM (
        SELECT 
            rider_id, 
            delivery_took_time,
            CASE 
                WHEN delivery_took_time < 15 THEN '5 star' 
                WHEN delivery_took_time BETWEEN 15 AND 20 THEN '4 star' 
                ELSE '3 star'
            END as stars
        FROM (
            SELECT 
                o.order_id, 
                o.order_time, 
                d.delivery_time,
                EXTRACT (EPOCH FROM (d.delivery_time - o.order_time * 
                    CASE WHEN d.delivery_time < o.order_time THEN INTERVAL '1 day'
                    ELSE INTERVAL '0 day' END )) / 60 AS  delivery_took_time,
                d.rider_id
            FROM orders o JOIN deliveries d 
            ON o.order_id = d.order_id 
            WHERE delivery_status = 'Delivered'
            ) as table1
        ) as table2 
group by 1, 2 
order by 1, 3 desc


-- Problem 15: Peak day of the week for each restaurant
WITH restaurant_day_orders AS (
    SELECT r.restaurant_name, TO_CHAR(o.order_date, 'Day') AS day_of_week,
           COUNT(o.order_id) AS total_orders,
           RANK() OVER (PARTITION BY r.restaurant_name ORDER BY COUNT(o.order_id) DESC) AS rank
    FROM orders o
    JOIN restaurants r ON o.restaurant_id = r.restaurant_id
    GROUP BY r.restaurant_name, day_of_week
)
SELECT restaurant_name, day_of_week, total_orders
FROM restaurant_day_orders
WHERE rank = 1;

-- Problem 16: Customer Lifetime Value (CLV)
SELECT c.customer_name, SUM(o.total_amount) AS clv
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name;

-- Problem 17: Monthly sales trend (comparing to previous month)
WITH monthly_sales AS (
    SELECT EXTRACT(YEAR FROM order_date) AS year,
           EXTRACT(MONTH FROM order_date) AS month,
           SUM(total_amount) AS total_sales
    FROM orders
    GROUP BY year, month
    ORDER BY year, month
)
SELECT year, month, total_sales,
       LAG(total_sales) OVER (ORDER BY year, month) AS previous_month_sales
FROM monthly_sales;

-- Problem 18: Rider efficiency (min and max average delivery time)
WITH avg_delivery_time AS (
    SELECT d.rider_id, AVG(EXTRACT(EPOCH FROM (d.delivery_time - o.order_time))/60) AS avg_time
    FROM deliveries d
    JOIN orders o ON d.order_id = o.order_id
    WHERE d.delivery_status = 'Delivered'
    GROUP BY d.rider_id
)
SELECT MIN(avg_time) AS min_avg_delivery_time, MAX(avg_time) AS max_avg_delivery_time
FROM avg_delivery_time;

-- Problem 19: Seasonal demand spikes for a specific item (e.g., 'Butter Chicken')
select 
    order_item , 
    seasons, 
    count(order_id) as total_orders
    from (
        select
            *,
            extract(month from order_date) as month,
            case 
                when extract(month from order_date) between 3 and 5 then 'Spring'
                when extract(month from order_date) between 6 and 8 then 'Summer'
                else 'Winter'
            end as seasons 
        from orders
    ) as table1
group by 1, 2 
order by 1, 3 desc


-- Problem 20: Rank cities by total revenue for 2023
WITH city_revenue AS (
    SELECT r.city, SUM(o.total_amount) AS total_revenue
    FROM orders o
    JOIN restaurants r ON o.restaurant_id = r.restaurant_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 2023
    GROUP BY r.city
)
SELECT city, total_revenue, RANK() OVER (ORDER BY total_revenue DESC) AS city_rank
FROM city_revenue;