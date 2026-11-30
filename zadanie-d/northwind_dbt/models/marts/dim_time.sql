-- dimenzia casu: jeden riadok = jedna sekunda dna (86 400 riadkov)
-- kluc time_id je v tvare HHMMSS (napr. 163340 = 16:33:40)
-- hodina a cast dna su vyclenene do podriadenych dimenzii
--
-- Pozn.: objednavky Northwind maju v zdroji iba datum (cas je vzdy
-- 00:00:00), preto vsetky fakty odkazuju na time_id = 0. Dimenziu
-- ponechavame, lebo je sucastou navrhu snehovej vlocky (Seminar 7, Zadanie 1d).
WITH seconds AS (
    SELECT
        sec / 3600 AS hour,
        (sec / 60) % 60 AS minute,
        sec % 60 AS second
    FROM GENERATE_SERIES(0, 86399) AS gs(sec)
)
SELECT
    s.hour * 10000 + s.minute * 100 + s.second AS time_id,
    s.minute,
    s.second,
    CASE WHEN s.hour < 12 THEN 'AM' ELSE 'PM' END AS ampm,
    h.hour_id,
    p.part_of_day_id
FROM seconds s
JOIN {{ ref('sdim_hour') }} h ON h.hour_id = s.hour
JOIN {{ ref('sdim_part_of_day') }} p
    ON p.part_of_day = CASE
        WHEN s.hour BETWEEN 5 AND 11 THEN 'morning'
        WHEN s.hour BETWEEN 12 AND 17 THEN 'afternoon'
        WHEN s.hour BETWEEN 18 AND 21 THEN 'evening'
        ELSE 'night'
    END
