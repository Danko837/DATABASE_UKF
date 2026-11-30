-- podriadena dimenzia produktu (snehova vlocka): mesta dodavatelov
-- supplier_city_id je umely kluc pridelovany podla abecedneho poradia
WITH cities AS (
    SELECT DISTINCT city AS city_name
    FROM {{ ref('stg_suppliers') }}
    WHERE city IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY city_name)::INT AS supplier_city_id,
    city_name
FROM cities
