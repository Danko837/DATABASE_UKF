-- podriadena dimenzia produktu (snehova vlocka): krajiny dodavatelov
-- supplier_country_id je umely kluc pridelovany podla abecedneho poradia
WITH countries AS (
    SELECT DISTINCT country AS country_name
    FROM {{ ref('stg_suppliers') }}
    WHERE country IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY country_name)::INT AS supplier_country_id,
    country_name
FROM countries
