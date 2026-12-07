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
