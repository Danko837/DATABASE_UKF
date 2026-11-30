-- podriadena dimenzia zakaznika (snehova vlocka): krajiny zakaznikov
-- country_id je umely kluc pridelovany podla abecedneho poradia
WITH countries AS (
    SELECT DISTINCT country AS country_name
    FROM {{ ref('stg_customers') }}
    WHERE country IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY country_name)::INT AS country_id,
    country_name
FROM countries
