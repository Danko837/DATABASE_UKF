-- podriadena dimenzia datumu (snehova vlocka): mesiac v roku
SELECT
    m AS month_id,
    m AS month,
    TO_CHAR(MAKE_DATE(1996, m, 1), 'FMMonth') AS month_name
FROM GENERATE_SERIES(1, 12) AS gs(m)
