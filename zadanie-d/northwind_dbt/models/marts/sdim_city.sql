-- podriadena dimenzia zakaznika (snehova vlocka): mesta zakaznikov
-- city_id je umely kluc pridelovany podla abecedneho poradia
WITH cities AS (
    SELECT DISTINCT city AS city_name
    FROM {{ ref('stg_customers') }}
    WHERE city IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY city_name)::INT AS city_id,
    city_name
FROM cities
