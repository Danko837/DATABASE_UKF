-- Fakt sa plni cez JOIN na dimenzie, ktory by polozku bez zhody potichu
-- vyradil. Test zlyha (vrati riadok), ak pocet riadkov faktu nesedi
-- s poctom poloziek objednavok v silver vrstve.
WITH counts AS (
    SELECT
        (SELECT COUNT(*) FROM {{ ref('fact_orders') }}) AS fact_rows,
        (SELECT COUNT(*) FROM {{ ref('stg_order_details') }}) AS source_rows
)
SELECT *
FROM counts
WHERE fact_rows <> source_rows
