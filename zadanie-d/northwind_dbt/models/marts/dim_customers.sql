-- dimenzia zakaznika; adresa, mesto a krajina su vyclenene do podriadenych
-- dimenzii sdim_address, sdim_city a sdim_country (snehova vlocka)
-- umele kluce dohladame cez prirodzene hodnoty; pri postal_code pouzivame
-- IS NOT DISTINCT FROM, aby sa sparovali aj riadky s NULL
SELECT
    c.customer_id,
    c.customer_name,
    a.address_id,
    ci.city_id,
    co.country_id
FROM {{ ref('stg_customers') }} c
LEFT JOIN {{ ref('sdim_address') }} a
    ON a.address = c.address
   AND a.postal_code IS NOT DISTINCT FROM c.postal_code
LEFT JOIN {{ ref('sdim_city') }} ci ON ci.city_name = c.city
LEFT JOIN {{ ref('sdim_country') }} co ON co.country_name = c.country
