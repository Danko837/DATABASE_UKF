-- zamestnanci
-- birthdate je v zdroji casova znacka s casom 00:00:00, staci nam datum
SELECT
    employeeid AS employee_id,
    TRIM(lastname) AS last_name,
    TRIM(firstname) AS first_name,
    birthdate::DATE AS birth_date,
    NULLIF(TRIM(photo), '') AS photo,
    NULLIF(TRIM(notes), '') AS notes
FROM {{ source('bronze', 'employees') }}
