-- podriadena dimenzia zakaznika (snehova vlocka): adresy zakaznikov
-- address_id je umely kluc; postal_code moze byt NULL
WITH addresses AS (
    SELECT DISTINCT address, postal_code
    FROM {{ ref('stg_customers') }}
    WHERE address IS NOT NULL
)
SELECT
    ROW_NUMBER() OVER (ORDER BY address, postal_code)::INT AS address_id,
    address,
    postal_code
FROM addresses
