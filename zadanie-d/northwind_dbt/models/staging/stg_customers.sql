-- zakaznici
-- NULLIF prevedie prazdny retazec na NULL (napr. zakaznik 37 ma v CSV
-- postalcode zapisany ako "", co \COPY nacita ako prazdny text, nie NULL)
SELECT
    customerid AS customer_id,
    TRIM(customername) AS customer_name,
    NULLIF(TRIM(contactname), '') AS contact_name,
    NULLIF(TRIM(address), '') AS address,
    NULLIF(TRIM(city), '') AS city,
    NULLIF(TRIM(postalcode), '') AS postal_code,
    NULLIF(TRIM(country), '') AS country
FROM {{ source('bronze', 'customers') }}
