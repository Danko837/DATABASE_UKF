-- hlavicky objednavok: jeden riadok = jedna objednavka
-- ordered_at ponechavame ako casovu znacku, z nej sa v gold vrstve
-- odvodia kluce do dimenzie datumu aj casu
SELECT
    orderid AS order_id,
    customerid AS customer_id,
    employeeid AS employee_id,
    orderdate AS ordered_at,
    shipperid AS shipper_id
FROM {{ source('bronze', 'orders') }}
