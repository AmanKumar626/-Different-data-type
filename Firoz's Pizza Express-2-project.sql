CREATE DATABASE Firoz_Pizza_Express;



-- ==========================================================
-- 1. Runners
-- ==========================================================
CREATE TABLE runners (
  runner_id SERIAL PRIMARY KEY,
  registration_date DATE
);

INSERT INTO runners (runner_id, registration_date) VALUES
(1, '2025-06-01'),
(2, '2025-06-05'),
(3, '2025-06-10'),
(4, '2025-06-15');


-- ==========================================================
-- 2. Pizza Names
-- ==========================================================
CREATE TABLE pizza_names (
  pizza_id SERIAL PRIMARY KEY,
  pizza_name VARCHAR(50)
);

INSERT INTO pizza_names (pizza_id, pizza_name) VALUES
(1, 'Margherita'),
(2, 'Paneer Tikka');


-- ==========================================================
-- 3. Pizza Ingredients (master list)
-- ==========================================================
CREATE TABLE pizza_ingredients (
  ingredient_id SERIAL PRIMARY KEY,
  ingredient_name VARCHAR(50)
);

INSERT INTO pizza_ingredients (ingredient_id, ingredient_name) VALUES
(1, 'Cheese'),
(2, 'Tomato'),
(3, 'Basil'),
(4, 'Paneer'),
(5, 'Capsicum'),
(6, 'Olives');


-- ==========================================================
-- 4. Pizza Recipes (mapping pizzas to ingredients)
-- ==========================================================
CREATE TABLE pizza_recipes (
  pizza_id INT,
  ingredient_id INT,
  PRIMARY KEY (pizza_id, ingredient_id),
  FOREIGN KEY (pizza_id) REFERENCES pizza_names(pizza_id),
  FOREIGN KEY (ingredient_id) REFERENCES pizza_ingredients(ingredient_id)
);

INSERT INTO pizza_recipes (pizza_id, ingredient_id) VALUES
(1, 1), -- Margherita -> Cheese
(1, 2), -- Margherita -> Tomato
(1, 3), -- Margherita -> Basil
(2, 1), -- Paneer Tikka -> Cheese
(2, 4), -- Paneer Tikka -> Paneer
(2, 5); -- Paneer Tikka -> Capsicum


-- ==========================================================
-- 5. Customer Orders
-- ==========================================================
CREATE TABLE customer_orders (
  order_item_id SERIAL PRIMARY KEY,
  order_id INT,
  customer_id INT,
  pizza_id INT,
  exclusions VARCHAR(100),
  extras VARCHAR(100),
  order_time TIMESTAMP,
  FOREIGN KEY (pizza_id) REFERENCES pizza_names(pizza_id)
);

INSERT INTO customer_orders (order_id, customer_id, pizza_id, exclusions, extras, order_time) VALUES
(1, 201, 1, '', '', '2025-06-20 18:00:00'),
(2, 202, 1, '', '', '2025-06-20 18:05:00'),
(3, 203, 2, '', '5', '2025-06-21 19:30:00'),
(3, 203, 1, '4', '', '2025-06-21 19:30:00'),
(4, 204, 2, '', '', '2025-06-22 20:00:00'),
(5, 205, 1, '4', '5', '2025-06-22 21:15:00'),
(6, 202, 2, '', '6', '2025-06-23 17:45:00'),
(7, 206, 1, '', '', '2025-06-23 18:30:00'),
(8, 207, 2, '', '1,6', '2025-06-23 19:15:00');


-- ==========================================================
-- 6. Runner Orders (delivery info, one row per order_id)
-- ==========================================================
CREATE TABLE runner_orders (
  order_id INT,
  runner_id INT,
  pickup_time TIMESTAMP,
  distance_km NUMERIC(5,2),
  duration_mins INT,
  cancellation VARCHAR(50),
  FOREIGN KEY (runner_id) REFERENCES runners(runner_id)
);

INSERT INTO runner_orders (order_id, runner_id, pickup_time, distance_km, duration_mins, cancellation) VALUES
(1, 1, '2025-06-20 18:10:00', 5.2, 15, ''),
(2, 2, '2025-06-20 18:15:00', 3.8, 12, ''),
(3, 1, '2025-06-21 19:40:00', 7.5, 20, ''),
(4, 3, NULL, NULL, NULL, 'Restaurant cancelled'),
(5, 4, '2025-06-22 21:25:00', 4.5, 14, ''),
(6, 2, '2025-06-23 17:55:00', 6.0, 18, ''),
(7, 3, '2025-06-23 18:40:00', 2.5, 9, ''),
(8, 1, '2025-06-23 19:25:00', 8.2, 22, '');




--Goal By the end of this project, you will gain hands-on practice with joins, aggregation, date/time manipulation, 
--string aggregation, conditional logic, CTEs and window functions — all while analyzing a real-world inspired pizza express business 
--case. Analytical Questions
--=======================================A. Runner Activity Metrics===================================================================
--1. How many runners signed up each week? (Assume week starts Monday.)
select 
       Date_trunc('week', registration_date) as week, -------(Monday of Week)---
	   count(*) as runner_signed
from runners
group by date_trunc('week',registration_date) 
order by week;



select extract(week from registration_date) as week,
       count(*) as runner_signed
from runners
group by extract(week from registration_date) 
order by week;

--2. What's the average time (in minutes) between runner registration and their first pickup? 
 SELECT
  ROUND(
    AVG(
      EXTRACT(EPOCH FROM (ro.pickup_time - r.registration_date)) / 60
    ),
    2
  ) AS avg_minutes_to_first_pickup
FROM runners r
JOIN runner_orders ro
  ON r.runner_id = ro.runner_id
WHERE ro.pickup_time IS NOT NULL;


--3. What’s the successful delivery count per runner? 
select runner_id,
      count(order_id) as success_delivery 
from runner_orders 
where duration_mins is not null
group by runner_id
order by runner_id;


--4. Delivery success rate per runner (ratio of non-cancelled to total assigned orders)?
select runner_id, 
        round(sum(case when cancellation= '' then 1 else 0 end)::NUMERIC/ count(*),2) as rate_runner
		from runner_orders
		group by runner_id
		order by runner_id;


--5. Average speed per runner (distance/duration); any noticeable trends? 
select runner_id,
     round(avg(distance_km/duration_mins),2)
from runner_orders
where cancellation=''
group by runner_id
order by runner_id;





--======================================B. Order & Delivery Insights=================================================================
--1. Total number of pizzas ordered. 
select  count(*) as total_pizza_ordered from customer_orders;


--2. Unique customer orders count. 
select
      count(distinct order_id) as customer_order_count  
	  from customer_orders ;


--3. Average waiting time (order_time to pickup_time) for successful deliveries.
select round(avg(extract(EPOCH from (order_time-pickup_time))/60),2) as avg_waiting_time
from customer_orders co
join runner_orders ro
on co.order_id=ro.order_id
where cancellation='';

--4. Difference between longest and shortest delivery durations. 
select max(duration_mins)-min(duration_mins) as delivery_duration_diff
		from runner_orders 
		where cancellation='';



--=====================================C. Ingredient Optimization==================================================================
--1. List standard ingredients per pizza (by name). 
select pizza_name,
       ingredient_name
	   from pizza_ingredients pi
	   join pizza_recipes pr
	   on pi.ingredient_id=pr.ingredient_id
	   join pizza_names pn
	   on pr.pizza_id=pn.pizza_id;



--2. Most commonly added extra ingredient (name). 
SELECT 
    pi.ingredient_name,
    COUNT(*) AS extra_count
FROM customer_orders co
CROSS JOIN LATERAL
    UNNEST(STRING_TO_ARRAY(NULLIF(co.extras, ''), ',')) AS e(ingredient_id)
JOIN pizza_ingredients pi
    ON pi.ingredient_id = e.ingredient_id::INT
GROUP BY pi.ingredient_name
ORDER BY extra_count DESC
LIMIT 1;



--3. Most commonly excluded ingredient. 
SELECT 
    pi.ingredient_name,
    COUNT(*) AS exclusion_count
FROM customer_orders co
CROSS JOIN LATERAL
    UNNEST(STRING_TO_ARRAY(NULLIF(co.exclusions, ''), ',')) AS e(ingredient_id)
JOIN pizza_ingredients pi
    ON pi.ingredient_id = e.ingredient_id::INT
GROUP BY pi.ingredient_name
ORDER BY exclusion_count DESC
LIMIT 1;



--4. Total count of each ingredient used in delivered pizzas, sorted descending. 
WITH delivered_orders AS (
    SELECT co.*
    FROM customer_orders co
    JOIN runner_orders ro
        ON co.order_id = ro.order_id
    WHERE ro.cancellation = ''
),

-- Standard ingredients excluding removed ingredients
base_ingredients AS (
    SELECT
        d.order_item_id,
        pi.ingredient_id,
        pi.ingredient_name
    FROM delivered_orders d
    JOIN pizza_recipes pr
        ON d.pizza_id = pr.pizza_id
    JOIN pizza_ingredients pi
        ON pr.ingredient_id = pi.ingredient_id
    WHERE NOT EXISTS (
        SELECT 1
        FROM UNNEST(
            STRING_TO_ARRAY(NULLIF(d.exclusions, ''), ',')
        ) AS ex(ingredient_id)
        WHERE ex.ingredient_id::INT = pi.ingredient_id
    )
),

-- Additional ingredients
extra_ingredients AS (
    SELECT
        d.order_item_id,
        pi.ingredient_id,
        pi.ingredient_name
    FROM delivered_orders d
    CROSS JOIN LATERAL
        UNNEST(
            STRING_TO_ARRAY(NULLIF(d.extras, ''), ',')
        ) AS ex(ingredient_id)
    JOIN pizza_ingredients pi
        ON pi.ingredient_id = ex.ingredient_id::INT
),

-- Combine standard and extra ingredients
all_ingredients AS (
    SELECT * FROM base_ingredients

    UNION ALL

    SELECT * FROM extra_ingredients
)

SELECT
    ingredient_name,
    COUNT(*) AS total_ingredient_used
FROM all_ingredients
GROUP BY ingredient_name
ORDER BY total_ingredient_used DESC;






















