-- podriadena dimenzia produktu (snehova vlocka): kategorie produktov
SELECT
    category_id,
    category_name
FROM {{ ref('stg_categories') }}
