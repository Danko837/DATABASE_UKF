-- kategorie produktov
-- datove typy su nastavene uz v bronze vrstve, v stagingu premenujeme stlpce
-- na jednoznacne nazvy a odstranime okrajove medzery v textoch
SELECT
    categoryid AS category_id,
    TRIM(categoryname) AS category_name,
    NULLIF(TRIM(description), '') AS description
FROM {{ source('bronze', 'categories') }}
