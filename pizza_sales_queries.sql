1-- retrieve the total number of order placed

SELECT 
    COUNT(order_id) AS total_orders
FROM
    orders;

2-- calculate total revenue generated from pizza sales

SELECT 
    ROUND(SUM(quantity * price), 2) AS total_revenue
FROM
    order_details o
        JOIN
    pizzas p ON o.pizza_id = p.pizza_id;

3-- identify the highest priced pizza

SELECT 
    pt.name, price AS highest_priced_pizza
FROM
    pizzas p
        JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;

4-- identify the most common pizza size ordered

SELECT 
    size
FROM
    (SELECT 
        size, COUNT(o.order_details_id) AS order_count
    FROM
        order_details o
    JOIN pizzas p ON o.pizza_id = p.pizza_id
    GROUP BY size
    ORDER BY order_count DESC
    LIMIT 1) AS t;

5-- list the top 5 most ordered pizza types along with their quantity

SELECT 
    pt.name, SUM(o.quantity) AS Quantity
FROM
    order_details o
        JOIN
    pizzas p ON p.pizza_id = o.pizza_id
        JOIN
    pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.name
ORDER BY Quantity DESC
LIMIT 5;

6-- join the necessary tables to find the total quantity of each category ordered
SELECT 
    pt.category, SUM(quantity) AS total_quantity
FROM
    pizza_types pt
        JOIN
    pizzas p ON p.pizza_type_id = pt.pizza_type_id
        JOIN
    order_details o ON o.pizza_id = p.pizza_id
GROUP BY category
ORDER BY total_quantity DESC;

7-- determine the distribution of orders by hour of the day

SELECT 
    HOUR(time) AS Hours, COUNT(o.order_id)
FROM
    orders o
        JOIN
    order_details od ON o.order_id = od.order_id
GROUP BY Hours
ORDER BY Hours;

8-- find the category wise distribution of pizzas

SELECT 
    category, COUNT(name)
FROM
    pizza_types
GROUP BY category;

9-- Group the orders by date and calculate the average number of pizzas ordered per day.

SELECT 
    ROUND(AVG(total), 2)
FROM
    (SELECT 
        date, SUM(quantity) AS total
    FROM
        order_details od
    JOIN orders o ON od.order_id = o.order_id
    GROUP BY date) t;

10-- Determine the top 3 most ordered pizza types based on revenue.

SELECT 
    name, SUM(price * quantity) AS revenue
FROM
    pizzas p
        JOIN
    order_details od ON p.pizza_id = od.pizza_id
        JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY name
ORDER BY revenue DESC
LIMIT 3;

11-- Calculate the percentage contribution of each pizza type to total revenue.

SELECT 
    category,
    ROUND((SUM(price * quantity)) / (SELECT 
                    ROUND(SUM(quantity * price), 2) AS total_revenue
                FROM
                    order_details o
                        JOIN
                    pizzas p ON o.pizza_id = p.pizza_id),
            2) * 100 AS revenue
FROM
    pizzas p
        JOIN
    order_details od ON p.pizza_id = od.pizza_id
        JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY category
ORDER BY revenue DESC;

12-- Analyze the cumulative revenue generated over time.

select date,
sum(revenue) over(order by date) as cum_revenue 
from (select date,sum(quantity*price) as revenue 
from orders o join order_details od on o.order_id=od.order_id 
join pizzas p on p.pizza_id=od.pizza_id 
group by date) as sales;

13-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.

select name,category,revenue from 
(select name,category,sum(price*quantity) as revenue,
rank() over(partition by category order by sum(price*quantity) desc) as r 
from pizza_types pt join pizzas p on pt.pizza_type_id=p.pizza_type_id 
join order_details od on od.pizza_id=p.pizza_id 
group by category,name) as t 
where t.r in (1,2,3);
