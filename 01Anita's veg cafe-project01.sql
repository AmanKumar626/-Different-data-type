CREATE DATABASE Anitas_Veg_Cafe;






DROP TABLE IF EXISTS Sales;

CREATE TABLE Sales (
             customer_id VARCHAR(100) NOT NULL,
			 order_date DATE,
			 product_id INTEGER
);

INSERT INTO Sales (customer_id, order_date, product_id)
       VALUES('Aarav',	'2021-01-01',	1),
              ('Aarav',	'2021-01-01',	2),
              ('Aarav',	'2021-01-07',	2),
              ('Aarav',	'2021-01-10',	3),
              ('Aarav',	'2021-01-11',	3),
              ('Aarav',	'2021-01-11',	3),
              ('Meera',	'2021-01-01',	2),
              ('Meera',	'2021-01-02',	2),
              ('Meera',	'2021-01-04',	1),
              ('Meera',	'2021-01-11',	1),
              ('Meera',	'2021-01-16',	3),
              ('Meera',	'2021-02-01',	3),
              ('Rohan',	'2021-01-01',	3),
              ('Rohan',	'2021-01-01',	3),
              ('Rohan',	'2021-01-07',	3);


select * from sales;







DROP TABLE IF EXISTS Menu;

CREATE TABLE Menu (
             product_id INTEGER NOT NULL,
			 product_name VARCHAR(50),
			 price INTEGER NOT NULL
);

INSERT INTO Menu ( product_id, product_name, price)
       VALUES(1, 'Paneer Butter Masala', 180),
             (2, 'Veg Biryani',	150),
             (3, 'Masala Dosa',	120);

SELECT * FROM Menu;






DROP TABLE IF EXISTS Customers;

CREATE TABLE Customers (
             customer_id VARCHAR (100) NOT NULL,
		     join_date TIMESTAMP
);

INSERT INTO Customers (customer_id, join_date)
     VALUES('Aarav', '2021-01-07'),
('Meera', '2021-01-09');


select * from customers;



--1. What is the total amount each customer has spent at the café? 
select s.customer_id,
       sum(m.price) as total_amount
from sales s
join menu m
on s.product_id=m.product_id
group by s.customer_id
order by total_amount desc;   

--2. How many distinct days has each customer placed an order? 
select customer_id,
       count(distinct order_date) as distinct_days
from sales
group by customer_id
order by distinct_days desc;

--3. What was the first dish ordered by each customer?
select distinct(s.customer_id) customer_id,
       m.product_id,
	   m.product_name,
	   s.order_date
from sales s
join menu m
on s.product_id=m.product_id
order by s.customer_id, s.order_date;

select * from (select distinct(s.customer_id) customer_id,
       m.product_id,
	   m.product_name,
	   s.order_date,
row_number() over(partition by s.customer_id order by s.order_date) as rank_order
from sales s
join menu m
on s.product_id=m.product_id)
where rank_order=1;

--4. Which menu item is the most popular overall? 
select m.product_id,
       m.product_name,
	   m.price,
	   count(s.*) as total_order
from menu m
join sales s
on m.product_id=s.product_id
group by m.product_id,
       m.product_name,
	   m.price
order by total_order desc
limit  1;
--5. What is the most frequently ordered dish for each customer? 
with frequently_order as
(select s.customer_id,
        s.product_id,
		m.product_name,
	   count(s.order_date) as total_order,
Rank() over (partition by s.customer_id order by count(s.*) desc) as rnk
from sales s
join menu m
on s.product_id=m.product_id
group by s.customer_id, s.product_id, m.product_name)
select *
from frequently_order
where rnk=1;


--6. After joining the loyalty program, what dish did each member first order?
select *
from(select s.customer_id,
      s. product_id,
	  m.product_name,
	  s.order_date,
	  c.join_date,
row_number() over(partition by s.customer_id order by s.order_date) as rnk
from sales s
join customers c
on s.customer_id=c.customer_id
join menu m
on s.product_id=m.product_id
where c.join_date<s.order_date)
where rnk=1;
--7. Before joining the loyalty program, what dish did each customer order last? 
select distinct s.customer_id,
      s. product_id,
	  m.product_name,s.order_date
from sales s
join customers c
on s.customer_id=c.customer_id
join menu m
on s.product_id=m.product_id
where s.order_date<c.join_date
order by s.customer_id, s.product_id desc
--8. For each member, how many items and how much did they spend before joining? 
select s.customer_id,
      count(s. product_id),
	  m.product_name,
	 sum(m.price) as total_amount
from sales s
join customers c
on s.customer_id=c.customer_id
join menu m
on s.product_id=m.product_id
where c.join_date>s.order_date
group by s.customer_id, m.product_name
order by customer_id;

--9. If each ₹1 = 10 points, and Paneer Butter Masala earns double points, how many points does each customer earn? 
select s.customer_id,
	   sum(case when m.product_name='Paneer Butter Masala' then (price*10)*2
	   else price*10
	   end) as points
from sales s
join menu m
on s.product_id=m.product_id
group by s.customer_id
order by points desc;

--10. In their first loyalty week (starting from join_date), members earn double points on all items.
select s.customer_id,
	   sum(case when s.order_date between c.join_date and c.join_date+interval '6 days' then (m.price*10)*2
	   else m.price*10
	   end )as jan_points
from sales s
join menu m
on s.product_id=m.product_id
join customers c
on s.customer_id=c.customer_id
where s.order_date<='2021-01-31'
group by s.customer_id
order by jan_points desc;

--How many points do Aarav and Meera have by the end of January? 
