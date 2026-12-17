-- ============================================================
-- CAPSTONE PROJECT — DVD RENTAL DATABASE
-- PostgreSQL / pgAdmin 4
-- ============================================================


-- ============================================================
-- SECTION 1: DDL AND DML (SCENARIO-BASED)
-- ============================================================


-- ============================================================
-- SCENARIO 1
-- A new customer walks into the store to rent a movie.
-- You need to capture all the necessary information.
-- ============================================================


-- ------------------------------------------------------------
-- QUESTION 1
-- Write the DDL to create a new temporary table called
-- new_customer with appropriate fields.
-- ------------------------------------------------------------

CREATE TEMPORARY TABLE new_customer
(
    store_id INTEGER,
    first_name VARCHAR(45),
    last_name VARCHAR(45),
    email VARCHAR(50),
    address_id INTEGER,
    activebool BOOLEAN,
    create_date DATE DEFAULT CURRENT_DATE,
    last_update TIMESTAMP WITHOUT TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    active BOOLEAN DEFAULT 1
);


-- Mohammed Omer's address information:
-- address_id = 606
-- address = 123 Bole rd
-- district = Arada
-- city_id = 6
-- phone = 911111213


-- ------------------------------------------------------------
-- QUESTION 2
-- Insert a record for the new customer into new_customer.
-- ------------------------------------------------------------

INSERT INTO new_customer
(
    store_id,
    first_name,
    last_name,
    email,
    address_id,
    activebool,
    create_date,
    last_update,
    active
)
VALUES
(
    1,
    'Mohammed',
    'Omer',
    'momer@gmail.com',
    606,
    TRUE,
    CURRENT_DATE,
    CURRENT_TIMESTAMP,
    1
);


-- Check temporary customer

SELECT *
FROM new_customer;



-- ------------------------------------------------------------
-- QUESTION 3
-- Insert the customer into the main customer table based
-- on the record in new_customer.
-- ------------------------------------------------------------

INSERT INTO customer
(
    store_id,
    first_name,
    last_name,
    email,
    address_id,
    activebool,
    create_date,
    last_update,
    active
)
SELECT
    store_id,
    first_name,
    last_name,
    email,
    address_id,
    activebool,
    create_date,
    last_update,
    active
FROM new_customer
RETURNING customer_id;


-- Actual customer created:
-- customer_id = 603

SELECT *
FROM customer
WHERE customer_id = 603;



-- ------------------------------------------------------------
-- QUESTION 4
-- Simulate a new rental.
-- Insert a new record into rental for this customer,
-- including rental date, inventory_id and staff_id.
-- Inventory_id is assumed to be available.
-- ------------------------------------------------------------

INSERT INTO rental
(
    rental_date,
    inventory_id,
    customer_id,
    staff_id,
    last_update
)
VALUES
(
    CURRENT_TIMESTAMP,
    3,
    603,
    2,
    CURRENT_TIMESTAMP
)
RETURNING rental_id;


-- Actual rental_id used for the payment:
-- rental_id = 16050



-- ------------------------------------------------------------
-- QUESTION 5
-- Insert a corresponding payment record for this rental,
-- recording the amount and payment date.
-- ------------------------------------------------------------

INSERT INTO payment
(
    customer_id,
    staff_id,
    rental_id,
    amount,
    payment_date
)
VALUES
(
    603,
    2,
    16050,
    0.99,
    '2026-08-22 10:26:44.49646'
)
RETURNING payment_id;


-- Actual payment created:
-- payment_id = 32099


-- Verify Mohammed Omer's payment

SELECT *
FROM payment
WHERE customer_id = 603
ORDER BY payment_id;



-- ============================================================
-- SCENARIO 2
-- A new film is released and needs to be added to the system.
-- ============================================================


-- ------------------------------------------------------------
-- QUESTION 6
-- Create a temporary table new_film.
-- ------------------------------------------------------------

CREATE TEMPORARY TABLE new_film
(
    title VARCHAR(255),
    description TEXT,
    release_year INTEGER,
    language_id INTEGER,
    rental_duration INTEGER,
    rental_rate NUMERIC(4,2),
    length INTEGER,
    replacement_cost NUMERIC(5,2),
    rating MPAA_RATING
);



-- ------------------------------------------------------------
-- QUESTION 7
-- Insert a record for the new film into new_film.
-- ------------------------------------------------------------

INSERT INTO new_film
(
    title,
    description,
    release_year,
    language_id,
    rental_duration,
    rental_rate,
    length,
    replacement_cost,
    rating
)
VALUES
(
    'OG Mandino',
    'Inspiring and uplifting movie',
    2026,
    1,
    2,
    3.00,
    130,
    24.99,
    'PG-13'
);


-- Check temporary film

SELECT *
FROM new_film;



-- ------------------------------------------------------------
-- QUESTION 8
-- Insert the new film into the main film table using
-- the data from new_film.
-- ------------------------------------------------------------

INSERT INTO film
(
    title,
    description,
    release_year,
    language_id,
    rental_duration,
    rental_rate,
    length,
    replacement_cost,
    rating
)
SELECT
    title,
    description,
    release_year,
    language_id,
    rental_duration,
    rental_rate,
    length,
    replacement_cost,
    rating
FROM new_film
RETURNING film_id;


-- Actual film created:
-- film_id = 1001
-- title = OG Mandino

SELECT *
FROM film
WHERE film_id = 1001;



-- ------------------------------------------------------------
-- QUESTION 9
-- Add inventory: insert 3 available copies of this new film
-- into the inventory table.
-- ------------------------------------------------------------

INSERT INTO inventory
(
    film_id,
    store_id
)
VALUES
    (1001, 1),
    (1001, 1),
    (1001, 2);


-- Verify inventory for OG Mandino

SELECT
    i.inventory_id,
    i.film_id,
    f.title,
    i.store_id
FROM inventory i
JOIN film f
    ON i.film_id = f.film_id
WHERE f.film_id = 1001;



-- ============================================================
-- SECTION 2: DQL — DATA QUERY LANGUAGE
-- ============================================================


-- ------------------------------------------------------------
-- QUESTION 8
-- List the top 10 longest movies along with their
-- length and title.
-- ------------------------------------------------------------

SELECT
    title,
    length
FROM film
ORDER BY length DESC
LIMIT 10;



-- ------------------------------------------------------------
-- QUESTION 9
-- Find all customers who have rented more than 10 movies.
-- ------------------------------------------------------------

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS "FULL_NAME",
    COUNT(r.rental_id) AS "TOTAL_RENTALS"
FROM customer c
JOIN rental r
    ON c.customer_id = r.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(r.rental_id) > 10
ORDER BY COUNT(r.rental_id) DESC;



-- ------------------------------------------------------------
-- QUESTION 10
-- Get the average rental rate for each movie rating.
-- ------------------------------------------------------------

SELECT
    rating,
    ROUND(AVG(rental_rate), 2) AS "AVERAGE_RENTAL_RATE"
FROM film
GROUP BY rating
ORDER BY rating;



-- ------------------------------------------------------------
-- QUESTION 11
-- Find the top 5 cities with the most customers.
-- ------------------------------------------------------------

SELECT
    ci.city,
    COUNT(cu.customer_id) AS "TOTAL_CUSTOMERS"
FROM city ci
JOIN address a
    ON ci.city_id = a.city_id
JOIN customer cu
    ON a.address_id = cu.address_id
GROUP BY ci.city
ORDER BY COUNT(cu.customer_id) DESC
LIMIT 5;



-- ------------------------------------------------------------
-- QUESTION 12
-- Show the total revenue collected by each staff member.
-- ------------------------------------------------------------

SELECT
    s.staff_id,
    CONCAT(s.first_name, ' ', s.last_name) AS "FULL_NAME",
    SUM(p.amount) AS "TOTAL_REVENUE"
FROM staff s
JOIN payment p
    ON s.staff_id = p.staff_id
GROUP BY
    s.staff_id,
    s.first_name,
    s.last_name
ORDER BY SUM(p.amount) DESC;



-- ------------------------------------------------------------
-- QUESTION 13
-- Retrieve the 10 most rented films along with
-- how many times each was rented.
-- ------------------------------------------------------------

SELECT
    f.title,
    COUNT(r.rental_id) AS "TOTAL_RENTALS"
FROM film f
JOIN inventory i
    ON f.film_id = i.film_id
JOIN rental r
    ON i.inventory_id = r.inventory_id
GROUP BY
    f.film_id,
    f.title
ORDER BY COUNT(r.rental_id) DESC
LIMIT 10;



-- ------------------------------------------------------------
-- QUESTION 14
-- Find the customer who has spent the most in total payments.
-- ------------------------------------------------------------

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS "FULL_NAME",
    SUM(p.amount) AS "TOTAL_PAYMENT"
FROM customer c
JOIN payment p
    ON c.customer_id = p.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY SUM(p.amount) DESC
LIMIT 1;



-- ------------------------------------------------------------
-- QUESTION 15
-- List all movies that have never been rented.
-- ------------------------------------------------------------

SELECT
    f.film_id,
    f.title
FROM film f
LEFT JOIN inventory i
    ON f.film_id = i.film_id
LEFT JOIN rental r
    ON i.inventory_id = r.inventory_id
WHERE r.rental_id IS NULL
ORDER BY f.title;



-- ============================================================
-- DQL CASE STUDY QUESTIONS
-- ============================================================


-- ============================================================
-- CASE STUDY 1: CUSTOMER BEHAVIOR ANALYSIS
--
-- The marketing team wants to identify loyal customers
-- to send special discount offers.
--
-- Find customers who:
-- 1. Rented more than 20 movies
-- 2. Spent more than $100
--
-- Return:
-- Full name
-- Email
-- Total rentals
-- Total amount paid
--
-- Sort highest amount spent first.
-- ============================================================

SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS "FULL_NAME",
    c.email,
    COUNT(DISTINCT r.rental_id) AS "TOTAL_RENTALS",
    SUM(p.amount) AS "TOTAL_AMOUNT_PAID"
FROM customer c
JOIN rental r
    ON c.customer_id = r.customer_id
JOIN payment p
    ON r.rental_id = p.rental_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
HAVING
    COUNT(DISTINCT r.rental_id) > 20
    AND SUM(p.amount) > 100
ORDER BY SUM(p.amount) DESC;



-- ============================================================
-- CASE STUDY 2: FILM PERFORMANCE REVIEW
--
-- The store manager wants to know which movies are
-- underperforming and might be removed from inventory.
--
-- Find films that have been rented fewer than 5 times.
--
-- Return:
-- Film title
-- Rental count
-- Average rental rate
--
-- Sort lowest rental count first.
-- Limit results to 20 films.
-- ============================================================

SELECT
    f.title,
    COUNT(r.rental_id) AS "TOTAL_RENTALS",
    ROUND(AVG(f.rental_rate), 2) AS "AVERAGE_RENTAL_RATE"
FROM film f
LEFT JOIN inventory i
    ON f.film_id = i.film_id
LEFT JOIN rental r
    ON i.inventory_id = r.inventory_id
GROUP BY
    f.film_id,
    f.title
HAVING COUNT(r.rental_id) < 5
ORDER BY COUNT(r.rental_id) ASC
LIMIT 20;


-- ============================================================
-- END OF CAPSTONE PROJECT
-- ============================================================