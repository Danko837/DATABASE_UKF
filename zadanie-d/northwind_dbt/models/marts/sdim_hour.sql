-- podriadena dimenzia casu (snehova vlocka): hodina dna
-- hour je 24-hodinovy format (0-23), hour_12 je 12-hodinovy format (1-12)
SELECT
    h AS hour_id,
    h AS hour,
    CASE WHEN h % 12 = 0 THEN 12 ELSE h % 12 END AS hour_12
FROM GENERATE_SERIES(0, 23) AS gs(h)
