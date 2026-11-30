-- Ktore kategorie produktov prinasaju najvacsie trzby?
-- revenue_share_pct je podiel kategorie na celkovych trzbach (okenna funkcia
-- SUM() OVER () nad uz agregovanymi trzbami kategorii)
SELECT
    c.category_name,
    COUNT(DISTINCT f.product_id) AS product_count,
    COUNT(DISTINCT f.order_id) AS order_count,
    SUM(f.quantity) AS total_quantity,
    SUM(f.quantity * f.product_price) AS revenue,
    ROUND(100 * SUM(f.quantity * f.product_price)
          / SUM(SUM(f.quantity * f.product_price)) OVER (), 1) AS revenue_share_pct
FROM {{ ref('fact_orders') }} f
JOIN {{ ref('dim_product') }} p ON p.product_id = f.product_id
JOIN {{ ref('sdim_categories') }} c ON c.category_id = p.category_id
GROUP BY c.category_name
