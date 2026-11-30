{{ config(
    indexes=[
        {'columns': ['order_detail_id'], 'unique': True},
        {'columns': ['order_id']},
        {'columns': ['date_id']},
        {'columns': ['time_id']},
        {'columns': ['customer_id']},
        {'columns': ['employee_id']},
        {'columns': ['shipper_id']},
        {'columns': ['product_id']}
    ]
) }}

-- faktova tabulka objednavok
-- zrno (grain): jeden riadok = jedna polozka objednavky, t. j. jeden produkt
-- v jednej objednavke. Objednavka moze mat viac produktov, preto je klucom
-- order_detail_id a order_id ostava ako degenerovana dimenzia.
-- JOIN na dimenzie ponecha iba polozky so znamym datumom, casom, zakaznikom,
-- zamestnancom, prepravcom a produktom; kluce date_id a time_id odvodime
-- z casovej znacky rovnakym formatom ako v dimenziach.
SELECT
    od.order_detail_id,
    o.order_id,
    dd.date_id,
    dt.time_id,
    dc.customer_id,
    de.employee_id,
    ds.shipper_id,
    dp.product_id,
    od.quantity,
    p.price AS product_price  -- jednotkova cena; trzba za polozku = quantity * product_price
FROM {{ ref('stg_order_details') }} od
JOIN {{ ref('stg_orders') }} o ON o.order_id = od.order_id
JOIN {{ ref('stg_products') }} p ON p.product_id = od.product_id
JOIN {{ ref('dim_date') }} dd ON dd.date_id = TO_CHAR(o.ordered_at, 'YYYYMMDD')::INT
JOIN {{ ref('dim_time') }} dt ON dt.time_id = TO_CHAR(o.ordered_at, 'HH24MISS')::INT
JOIN {{ ref('dim_customers') }} dc ON dc.customer_id = o.customer_id
JOIN {{ ref('dim_employees') }} de ON de.employee_id = o.employee_id
JOIN {{ ref('dim_shippers') }} ds ON ds.shipper_id = o.shipper_id
JOIN {{ ref('dim_product') }} dp ON dp.product_id = od.product_id
