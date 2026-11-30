-- produkty (cena je jednotkova cena produktu)
SELECT
    productid AS product_id,
    TRIM(productname) AS product_name,
    supplierid AS supplier_id,
    categoryid AS category_id,
    NULLIF(TRIM(unit), '') AS unit,
    price
FROM {{ source('bronze', 'products') }}
