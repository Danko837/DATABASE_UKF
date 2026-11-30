-- Ako sa vyvijali trzby a pocet objednavok v jednotlivych mesiacoch?
-- Pozn.: prvy (jul 1996) a posledny (februar 1997) mesiac nie su uplne,
-- data zacinaju 4. 7. 1996 a koncia 12. 2. 1997.
SELECT
    d.year,
    m.month,
    m.month_name,
    d.year || '-' || LPAD(m.month::TEXT, 2, '0') AS year_month,
    COUNT(DISTINCT f.order_id) AS order_count,
    SUM(f.quantity) AS total_quantity,
    SUM(f.quantity * f.product_price) AS revenue,
    ROUND(SUM(f.quantity * f.product_price) / COUNT(DISTINCT f.order_id), 2) AS avg_order_value
FROM {{ ref('fact_orders') }} f
JOIN {{ ref('dim_date') }} d ON d.date_id = f.date_id
JOIN {{ ref('sdim_month') }} m ON m.month_id = d.month_id
GROUP BY d.year, m.month, m.month_name
