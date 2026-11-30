-- podriadena dimenzia datumu (snehova vlocka): den
-- jeden riadok = kombinacia dna v mesiaci (1-31) a dna v tyzdni (1-7)
-- day_id = den v mesiaci * 10 + cislo dna v tyzdni podla ISO (1 = pondelok),
-- napr. 44 = stvrty den v mesiaci, ktory pripadol na stvrtok
-- nazov dna berieme z referencneho tyzdna: 1996-01-01 bol pondelok
SELECT
    dom * 10 + dow AS day_id,
    dom AS day,
    TO_CHAR(DATE '1996-01-01' + (dow - 1), 'FMDay') AS day_of_week
FROM GENERATE_SERIES(1, 31) AS d(dom)
CROSS JOIN GENERATE_SERIES(1, 7) AS w(dow)
