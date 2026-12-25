CREATE DATABASE ecommerce_analysis;

USE ecommerce_analysis;
SELECT DATABASE();

SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS total_returns FROM returns;

SELECT * FROM orders LIMIT 5;
SELECT * FROM returns LIMIT 5;

##Analysis 1: Return rate by product category
##Which product categories have the highest return rates?
SELECT
    o.category,
    COUNT(r.order_id) AS returned_orders,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        COUNT(r.order_id) * 100.0 / COUNT(DISTINCT o.order_id), 2
    ) AS return_rate
FROM orders o
LEFT JOIN returns r
ON o.order_id = r.order_id
GROUP BY o.category;

##Analysis 2 — Return reasons
##Why are customers returning products?
SELECT return_reason,
    COUNT(*) AS total_returns
FROM returns
GROUP BY return_reason
ORDER BY total_returns DESC;

## Analysis 3 — Seller return performance
##Which sellers have the highest number of returned orders?
SELECT
    o.seller_id,
    COUNT(DISTINCT r.order_id) AS returned_orders
FROM orders o
JOIN returns r
    ON o.order_id = r.order_id
GROUP BY o.seller_id
ORDER BY returned_orders DESC;

##Find the actual worst-performing sellers
SELECT
    o.seller_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.order_id) AS returned_orders,
    ROUND(
        COUNT(DISTINCT r.order_id) * 100.0 /
        COUNT(DISTINCT o.order_id), 2
    ) AS return_rate
FROM orders o
LEFT JOIN returns r
ON o.order_id = r.order_id
GROUP BY o.seller_id
ORDER BY return_rate DESC;

##Analysis 4: Does delivery time affect returns?
##Do orders with longer delivery times have higher return rates?
SELECT
    o.delivery_days,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.order_id) AS returned_orders,
    ROUND(
        COUNT(DISTINCT r.order_id) * 100.0 /
        COUNT(DISTINCT o.order_id), 2
    ) AS return_rate
FROM orders o
LEFT JOIN returns r
ON o.order_id = r.order_id
GROUP BY o.delivery_days
ORDER BY o.delivery_days;

##Analysis 5: Damaged returns by courier
##5	Which couriers have more damaged returns?
SELECT
    o.courier,
    COUNT(*) AS damaged_returns
FROM orders o
JOIN returns r
    ON o.order_id = r.order_id
WHERE r.return_reason = 'Damaged in transit'
GROUP BY o.courier
ORDER BY damaged_returns DESC;

##Analysis 6: Refund exposure
##How much money is being refunded to customers?
SELECT
    COUNT(*) AS total_returns,
    SUM(refund_amount) AS total_refund,
    ROUND(AVG(refund_amount), 2) AS average_refund
FROM returns;