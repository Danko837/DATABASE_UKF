-- podriadena dimenzia casu (snehova vlocka): cast dna
-- morning 5-11 h, afternoon 12-17 h, evening 18-21 h, night 22-4 h
SELECT
    part_of_day_id,
    part_of_day
FROM (
    VALUES
        (1, 'morning'),
        (2, 'afternoon'),
        (3, 'evening'),
        (4, 'night')
) AS t(part_of_day_id, part_of_day)
