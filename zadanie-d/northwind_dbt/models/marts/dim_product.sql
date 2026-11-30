-- dimenzia produktu; kategoria a udaje o dodavatelovi (adresa, mesto,
-- krajina) su vyclenene do podriadenych dimenzii (snehova vlocka)
-- dodavatel nema vlastnu dimenziu: jeho nazov je priamo v dim_product
-- umele kluce poddimenzii dohladame cez prirodzene hodnoty; pri postal_code
-- pouzivame IS NOT DISTINCT FROM, aby sa sparovali aj riadky s NULL
SELECT
    p.product_id,
    p.product_name,
    p.unit,
    s.supplier_name,
    cat.category_id,
    sa.supplier_address_id,
    sci.supplier_city_id,
    sco.supplier_country_id
FROM {{ ref('stg_products') }} p
LEFT JOIN {{ ref('stg_suppliers') }} s ON s.supplier_id = p.supplier_id
LEFT JOIN {{ ref('sdim_categories') }} cat ON cat.category_id = p.category_id
LEFT JOIN {{ ref('sdim_address_supplier') }} sa
    ON sa.address = s.address
   AND sa.postal_code IS NOT DISTINCT FROM s.postal_code
LEFT JOIN {{ ref('sdim_city_supplier') }} sci ON sci.city_name = s.city
LEFT JOIN {{ ref('sdim_country_supplier') }} sco ON sco.country_name = s.country
