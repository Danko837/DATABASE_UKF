-- dimenzia datumu: jeden riadok = jeden den
-- generujeme vsetky dni od prvej po poslednu objednavku, takze dimenzia
-- obsahuje aj dni bez objednavok (uzitocne pri casovych radoch)
-- kluc date_id je v tvare RRRRMMDD (napr. 19960704)
-- den, mesiac a stvrtrok su vyclenene do podriadenych dimenzii
WITH bounds AS (
    SELECT
        MIN(ordered_at)::DATE AS min_date,
        MAX(ordered_at)::DATE AS max_date
    FROM {{ ref('stg_orders') }}
),
calendar AS (
    -- GENERATE_SERIES nad datumami vracia casovu znacku, preto d::DATE
    SELECT gs.d::DATE AS order_date
    FROM bounds
    CROSS JOIN LATERAL GENERATE_SERIES(bounds.min_date, bounds.max_date, INTERVAL '1 day') AS gs(d)
)
SELECT
    TO_CHAR(c.order_date, 'YYYYMMDD')::INT AS date_id,
    c.order_date,
    EXTRACT(YEAR FROM c.order_date)::INT AS year,
    EXTRACT(WEEK FROM c.order_date)::INT AS week,
    d.day_id,
    m.month_id,
    q.quarter_id
FROM calendar c
JOIN {{ ref('sdim_day') }} d
    ON d.day_id = EXTRACT(DAY FROM c.order_date)::INT * 10 + EXTRACT(ISODOW FROM c.order_date)::INT
JOIN {{ ref('sdim_month') }} m ON m.month_id = EXTRACT(MONTH FROM c.order_date)::INT
JOIN {{ ref('sdim_quarter') }} q ON q.quarter_id = EXTRACT(QUARTER FROM c.order_date)::INT
