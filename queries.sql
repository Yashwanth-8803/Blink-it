USE blinkit;

-- Part B, task 1: verify stored day-part labels.
SELECT order_hour,
       day_part AS stored_day_part,
       CASE
           WHEN order_hour <= 10 THEN 'Morning'
           WHEN order_hour <= 15 THEN 'Afternoon'
           WHEN order_hour <= 20 THEN 'Evening'
           ELSE 'Late night'
       END AS expected_day_part
FROM orders
GROUP BY order_hour, day_part
ORDER BY order_hour;

SELECT COUNT(*) AS mismatch_count
FROM orders
WHERE day_part <> CASE
    WHEN order_hour <= 10 THEN 'Morning'
    WHEN order_hour <= 15 THEN 'Afternoon'
    WHEN order_hour <= 20 THEN 'Evening'
    ELSE 'Late night'
END;

-- Part B, tasks 2-4 and Part C, C1-C4: overall summaries.
SELECT order_hour,
       COUNT(*) AS orders,
       ROUND(100 * AVG(within_10_min), 1) AS compliance_pct,
       ROUND(AVG(delivery_minutes), 2) AS avg_delivery_minutes
FROM orders
GROUP BY order_hour
ORDER BY order_hour;

SELECT c.cluster_name,
       c.city,
       COUNT(*) AS orders,
       ROUND(100 * AVG(o.within_10_min), 1) AS compliance_pct,
       ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes
FROM orders o
JOIN dark_stores s ON s.store_id = o.store_id
JOIN clusters c ON c.cluster_id = s.cluster_id
GROUP BY c.cluster_id, c.cluster_name, c.city
ORDER BY compliance_pct, c.cluster_name;

SELECT cat.category_name,
       COUNT(*) AS orders,
       ROUND(100 * AVG(o.within_10_min), 1) AS compliance_pct,
       ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes
FROM orders o
JOIN categories cat ON cat.category_id = o.category_id
GROUP BY cat.category_id, cat.category_name
ORDER BY cat.category_name;

SELECT c.city,
       COUNT(*) AS orders,
       ROUND(100 * AVG(o.within_10_min), 1) AS compliance_pct,
       ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes
FROM orders o
JOIN dark_stores s ON s.store_id = o.store_id
JOIN clusters c ON c.cluster_id = s.cluster_id
GROUP BY c.city
ORDER BY c.city;

-- Part B, task 3: delivery-time distribution and flag consistency.
SELECT MIN(delivery_minutes) AS min_delivery_minutes,
       MAX(delivery_minutes) AS max_delivery_minutes,
       ROUND(AVG(delivery_minutes), 2) AS avg_delivery_minutes,
       ROUND(STDDEV_POP(delivery_minutes), 2) AS delivery_stddev
FROM orders;

WITH ranked_deliveries AS (
    SELECT delivery_minutes,
           ROW_NUMBER() OVER (ORDER BY delivery_minutes) AS row_num,
           COUNT(*) OVER () AS total_rows
    FROM orders
)
SELECT AVG(delivery_minutes) AS median_delivery_minutes
FROM ranked_deliveries
WHERE row_num IN (FLOOR((total_rows + 1) / 2), FLOOR((total_rows + 2) / 2));

SELECT delivery_minutes AS mode_delivery_minutes,
       COUNT(*) AS frequency
FROM orders
GROUP BY delivery_minutes
ORDER BY frequency DESC, delivery_minutes
LIMIT 1;

SELECT COUNT(*) AS flag_disagreements
FROM orders
WHERE within_10_min <> (delivery_minutes <= 10);

-- Part B, task 5: all cluster/day-part cells. Cells under 100 orders are
-- excluded from bottleneck ranking; the result retains them for reporting.
WITH cells AS (
    SELECT c.cluster_id,
           c.cluster_name,
           o.day_part,
           COUNT(*) AS orders,
           ROUND(100 * AVG(o.within_10_min), 1) AS compliance_pct,
           ROUND(AVG(o.delivery_minutes), 2) AS avg_delivery_minutes,
           SUM(o.within_10_min = 0) AS late_orders
    FROM orders o
    JOIN dark_stores s ON s.store_id = o.store_id
    JOIN clusters c ON c.cluster_id = s.cluster_id
    GROUP BY c.cluster_id, c.cluster_name, o.day_part
)
SELECT cluster_name,
       day_part,
       orders,
       compliance_pct,
       avg_delivery_minutes,
       late_orders,
       CASE WHEN orders < 100 THEN '<100' ELSE '' END AS qualification_marker,
       CASE WHEN orders >= 100
            THEN RANK() OVER (
                ORDER BY CASE WHEN orders >= 100 THEN compliance_pct END
            )
       END AS bottleneck_rank
FROM cells
ORDER BY cluster_name,
         FIELD(day_part, 'Morning', 'Afternoon', 'Evening', 'Late night');

-- Part B, task 6 and Part C, C5/C9: three lowest-compliance qualifying cells.
WITH cells AS (
    SELECT c.cluster_id,
           c.cluster_name,
           o.day_part,
           COUNT(*) AS orders,
           AVG(o.within_10_min) AS compliance_rate,
           SUM(o.within_10_min = 0) AS late_orders
    FROM orders o
    JOIN dark_stores s ON s.store_id = o.store_id
    JOIN clusters c ON c.cluster_id = s.cluster_id
    GROUP BY c.cluster_id, c.cluster_name, o.day_part
    HAVING COUNT(*) >= 100
)
SELECT cluster_name,
       day_part,
       orders,
       ROUND(100 * compliance_rate, 1) AS compliance_pct,
       late_orders,
       RANK() OVER (ORDER BY compliance_rate) AS bottleneck_rank
FROM cells
ORDER BY compliance_rate
LIMIT 3;

-- Part B, task 7: stage excess is relative to the overall dataset stage mean.
WITH baseline AS (
    SELECT AVG(pick_minutes) AS mean_pick_minutes,
           AVG(ride_minutes) AS mean_ride_minutes
    FROM orders
),
target_cells AS (
    SELECT c.cluster_name,
           o.day_part,
           COUNT(*) AS orders,
           AVG(o.pick_minutes) AS mean_pick_minutes,
           AVG(o.ride_minutes) AS mean_ride_minutes
    FROM orders o
    JOIN dark_stores s ON s.store_id = o.store_id
    JOIN clusters c ON c.cluster_id = s.cluster_id
    GROUP BY c.cluster_id, c.cluster_name, o.day_part
    HAVING COUNT(*) >= 100
)
SELECT t.cluster_name,
       t.day_part,
       t.orders,
       ROUND(t.mean_pick_minutes, 2) AS mean_pick_minutes,
       ROUND(t.mean_pick_minutes - b.mean_pick_minutes, 2) AS pick_excess_minutes,
       ROUND(t.mean_ride_minutes, 2) AS mean_ride_minutes,
       ROUND(t.mean_ride_minutes - b.mean_ride_minutes, 2) AS ride_excess_minutes,
       CASE WHEN t.mean_pick_minutes - b.mean_pick_minutes
                  > t.mean_ride_minutes - b.mean_ride_minutes
            THEN 'picking' ELSE 'riding' END AS slow_stage
FROM target_cells t
CROSS JOIN baseline b
WHERE (t.cluster_name = 'Andheri-Bandra West' AND t.day_part = 'Evening')
   OR (t.cluster_name = 'Whitefield-Marathahalli' AND t.day_part = 'Morning')
   OR (t.cluster_name = 'Koramangala-HSR' AND t.day_part = 'Afternoon')
ORDER BY t.cluster_name, t.day_part;

-- Category-level detail for the three diagnosed cells and the Fresh Produce
-- versus other-category pick-time comparison in Koramangala-HSR Afternoon.
SELECT c.cluster_name,
       o.day_part,
       cat.category_name,
       COUNT(*) AS orders,
       ROUND(100 * AVG(o.within_10_min), 1) AS compliance_pct,
       ROUND(AVG(o.pick_minutes), 2) AS mean_pick_minutes
FROM orders o
JOIN dark_stores s ON s.store_id = o.store_id
JOIN clusters c ON c.cluster_id = s.cluster_id
JOIN categories cat ON cat.category_id = o.category_id
WHERE (c.cluster_name = 'Andheri-Bandra West' AND o.day_part = 'Evening')
   OR (c.cluster_name = 'Whitefield-Marathahalli' AND o.day_part = 'Morning')
   OR (c.cluster_name = 'Koramangala-HSR' AND o.day_part = 'Afternoon')
GROUP BY c.cluster_name, o.day_part, cat.category_id, cat.category_name
ORDER BY c.cluster_name, o.day_part, cat.category_name;

SELECT CASE
           WHEN cat.category_name = 'Fresh Produce' THEN 'Fresh Produce'
           ELSE 'All other categories'
       END AS category_group,
       COUNT(*) AS orders,
       ROUND(AVG(o.pick_minutes), 2) AS mean_pick_minutes
FROM orders o
JOIN dark_stores s ON s.store_id = o.store_id
JOIN clusters c ON c.cluster_id = s.cluster_id
JOIN categories cat ON cat.category_id = o.category_id
WHERE c.cluster_name = 'Koramangala-HSR'
  AND o.day_part = 'Afternoon'
GROUP BY category_group
ORDER BY category_group;

-- Part B, task 8 and Part C, C8: weekly city trends, all orders.
SELECT c.city,
       o.order_week,
       COUNT(*) AS orders,
       ROUND(100 * AVG(o.within_10_min), 1) AS compliance_pct
FROM orders o
JOIN dark_stores s ON s.store_id = o.store_id
JOIN clusters c ON c.cluster_id = s.cluster_id
GROUP BY c.city, o.order_week
ORDER BY c.city, o.order_week;

-- Part B, task 8: compare the first two weeks with the last two weeks,
-- then repeat after removing the three diagnosed cluster/day-part cells.
WITH period_orders AS (
    SELECT c.city,
           CASE
               WHEN o.order_week IN (1, 2) THEN 'early'
               WHEN o.order_week IN (7, 8) THEN 'late'
           END AS period,
           c.cluster_name,
           o.day_part,
           o.within_10_min
    FROM orders o
    JOIN dark_stores s ON s.store_id = o.store_id
    JOIN clusters c ON c.cluster_id = s.cluster_id
    WHERE o.order_week IN (1, 2, 7, 8)
)
SELECT city,
       period,
       COUNT(*) AS orders,
       ROUND(100 * AVG(within_10_min), 1) AS compliance_pct
FROM period_orders
GROUP BY city, period
ORDER BY city, period;

WITH period_orders AS (
    SELECT c.city,
           CASE
               WHEN o.order_week IN (1, 2) THEN 'early'
               WHEN o.order_week IN (7, 8) THEN 'late'
           END AS period,
           c.cluster_name,
           o.day_part,
           o.within_10_min
    FROM orders o
    JOIN dark_stores s ON s.store_id = o.store_id
    JOIN clusters c ON c.cluster_id = s.cluster_id
    WHERE o.order_week IN (1, 2, 7, 8)
      AND NOT (
          (c.cluster_name = 'Andheri-Bandra West' AND o.day_part = 'Evening')
          OR (c.cluster_name = 'Whitefield-Marathahalli' AND o.day_part = 'Morning')
          OR (c.cluster_name = 'Koramangala-HSR' AND o.day_part = 'Afternoon')
      )
)
SELECT city,
       period,
       COUNT(*) AS orders,
       ROUND(100 * AVG(within_10_min), 1) AS compliance_pct
FROM period_orders
GROUP BY city, period
ORDER BY city, period;

-- Part C, C6-C7: lowest-compliance cluster in each city, and stores in
-- Andheri-Bandra West.
WITH cluster_summary AS (
    SELECT c.city,
           c.cluster_name,
           COUNT(*) AS orders,
           AVG(o.within_10_min) AS compliance_rate,
           ROW_NUMBER() OVER (
               PARTITION BY c.city ORDER BY AVG(o.within_10_min)
           ) AS city_rank
    FROM orders o
    JOIN dark_stores s ON s.store_id = o.store_id
    JOIN clusters c ON c.cluster_id = s.cluster_id
    GROUP BY c.city, c.cluster_id, c.cluster_name
)
SELECT city,
       cluster_name,
       orders,
       ROUND(100 * compliance_rate, 1) AS compliance_pct
FROM cluster_summary
WHERE city_rank = 1;

SELECT s.store_id,
       s.store_name,
       COUNT(o.order_id) AS orders,
       ROUND(100 * AVG(o.within_10_min), 1) AS compliance_pct
FROM dark_stores s
JOIN clusters c ON c.cluster_id = s.cluster_id
JOIN orders o ON o.store_id = s.store_id
WHERE c.cluster_name = 'Andheri-Bandra West'
GROUP BY s.store_id, s.store_name
ORDER BY s.store_id;

-- Part C, C9: late orders by bottleneck cell versus all remaining cells.
WITH cell_late AS (
    SELECT c.cluster_name,
           o.day_part,
           COUNT(*) AS orders,
           SUM(o.within_10_min = 0) AS late_orders
    FROM orders o
    JOIN dark_stores s ON s.store_id = o.store_id
    JOIN clusters c ON c.cluster_id = s.cluster_id
    GROUP BY c.cluster_name, o.day_part
),
segments AS (
    SELECT CASE
               WHEN (cluster_name = 'Andheri-Bandra West' AND day_part = 'Evening')
                 OR (cluster_name = 'Whitefield-Marathahalli' AND day_part = 'Morning')
                 OR (cluster_name = 'Koramangala-HSR' AND day_part = 'Afternoon')
               THEN CONCAT(cluster_name, ' - ', day_part)
               ELSE 'All other cells'
           END AS segment,
           SUM(late_orders) AS late_orders
    FROM cell_late
    GROUP BY segment
)
SELECT segment,
       late_orders,
       ROUND(100 * late_orders / SUM(late_orders) OVER (), 1) AS share_pct
FROM segments
ORDER BY late_orders DESC;

-- Part C, C10: distinct counts/selectivity and composite index definition.
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS distinct_order_id,
       COUNT(DISTINCT store_id) AS distinct_store_id,
       COUNT(DISTINCT category_id) AS distinct_category_id,
       COUNT(DISTINCT order_hour) AS distinct_order_hour,
       COUNT(DISTINCT day_part) AS distinct_day_part
FROM orders;

SHOW INDEX FROM orders;
