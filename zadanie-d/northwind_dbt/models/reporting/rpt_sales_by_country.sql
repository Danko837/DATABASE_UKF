-- Z ktorych krajin su zakaznici, ktori prinasaju najvacsie trzby?
SELECT
    co.country_name,
    COUNT(DISTINCT f.customer_id) AS customer_count,
    COUNT(DISTINCT f.order_id) AS order_count,
    SUM(f.quantity * f.product_price) AS revenue,
    ROUND(SUM(f.quantity * f.product_price) / COUNT(DISTINCT f.order_id), 2) AS avg_order_value,
    ROUND(100 * SUM(f.quantity * f.product_price)
          / SUM(SUM(f.quantity * f.product_price)) OVER (), 1) AS revenue_share_pct
FROM {{ ref('fact_orders') }} f
JOIN {{ ref('dim_customers') }} c ON c.customer_id = f.customer_id
JOIN {{ ref('sdim_country') }} co ON co.country_id = c.country_id
GROUP BY co.country_name
