-- Keep a log of any SQL queries you execute as you solve the mystery.

-- to filter out records to find the case
SELECT id, "year", "month", "day", street, description
FROM crime_scene_reports
WHERE description LIKE '%duck%';

-- 2025-07-28 10:15am at the Humphrey Street bakery. Case ID 295


SELECT id, name, "year", "month", "day", transcript
FROM interviews
WHERE year = 2025 
AND month = 7 
AND day = 28 
AND (transcript LIKE '%theft%' OR transcript LIKE '%thief%');

-- Sometime within ten minutes of the theft, I saw the thief get into a car in the bakery parking lot and drive away.
-- before I arrived at Emma's bakery, ATM on Leggett Street and saw the thief there withdrawing some money.
-- the earliest flight out of Fiftyville tomorrow


-- query to identify thief
WITH suspect_license_plate AS (
	SELECT license_plate
	FROM bakery_security_logs
	WHERE year = 2025 AND month = 7 AND day = 28 AND hour = 10 AND minute > 15 AND minute < 25
),
suspect_account AS (
	SELECT account_number
	FROM atm_transactions
	WHERE year = 2025 AND month = 7 AND day = 28 AND atm_location = 'Leggett Street' AND transaction_type = 'withdraw'
),
suspect_account_person AS (
	SELECT account_number, person_id, creation_year
	FROM bank_accounts
	WHERE account_number IN (SELECT account_number FROM suspect_account)
),
suspect_flight AS (
	SELECT id, origin_airport_id, destination_airport_id, "year", "month", "day", "hour", "minute"
	FROM flights
	WHERE year = 2025 AND month = 7 AND day = 29
	ORDER BY hour ASC
	LIMIT 1
),
suspect_passengers AS (
	SELECT flight_id, passport_number, seat
	FROM passengers
	WHERE flight_id = (SELECT id FROM suspect_flight)
),
suspect_phone_call AS (
	SELECT id, caller, receiver, "year", "month", "day", duration
	FROM phone_calls
	WHERE year = 2025 AND month = 7 AND day = 28
)
SELECT * FROM people
WHERE id IN (SELECT person_id FROM suspect_account_person)
AND license_plate IN (SELECT license_plate FROM suspect_license_plate)
AND passport_number IN (SELECT passport_number FROM suspect_passengers)
AND phone_number IN (SELECT caller FROM suspect_phone_call )

-- Bruce id 686048 passport_number 5773159633 phone number (367) 555-5533

WITH escape_flight AS (
	SELECT flight_id, passport_number, seat
	FROM passengers
	WHERE passport_number = 5773159633
)
SELECT destination_airport_id
FROM flights
WHERE id = (SELECT flight_id FROM escape_flight)

-- LaGuardia Airport - New York City


WITH suspect_accomplice_call AS (
	SELECT id, caller, receiver, "year", "month", "day", duration
	FROM phone_calls
	WHERE year = 2025 AND month = 7 AND day = 28 AND caller = '(367) 555-5533'
),
accomplice_phone_number AS (
	SELECT id, caller, receiver, "year", "month", "day", duration
	FROM phone_calls
	WHERE year = 2025 AND month = 7 AND day = 28 AND caller IN (SELECT receiver FROM suspect_accomplice_call)
)
SELECT * FROM people
WHERE phone_number = (SELECT caller FROM accomplice_phone_number)

-- Carl








