-- podriadena dimenzia datumu (snehova vlocka): stvrtrok
SELECT
    q AS quarter_id,
    q AS quarter,
    'Q' || q AS quarter_label
FROM GENERATE_SERIES(1, 4) AS gs(q)
