SELECT rolname, rolsuper, rolcanlogin FROM pg_roles WHERE rolname NOT LIKE 'pg_%';
SELECT grantee, privilege_type FROM information_schema.role_table_grants WHERE table_name = 'customer';
SELECT * FROM pg_policies;
SELECT datname, datallowconn, datconnlimit FROM pg_database WHERE datname = 'dvd_rental';

-- TASK 2: Role-based authentication model
-- 1. Create a new user with connection ability
CREATE USER rentaluser WITH PASSWORD 'rentalpassword';
GRANT CONNECT ON DATABASE dvdrental TO rentaluser;


-- 2. Grant SELECT on customer table and Check
GRANT SELECT ON customer TO rentaluser;


-- 3. Create group 'rental' and add user
CREATE ROLE rental_group; 
GRANT rental_group TO rentaluser;

-- 4. Grant INSERT and UPDATE on 'rental' table
GRANT INSERT, UPDATE ON rental TO rental_group;
INSERT INTO rental (rental_date, inventory_id, customer_id, return_date, staff_id) VALUES (NOW(), 1, 1, NULL, 1);
UPDATE rental SET return_date = NOW() WHERE rental_id = (SELECT max(rental_id) FROM rental);

-- 5. Revoke INSERT permission and check denial
REVOKE INSERT ON rental FROM rental_group;
 INSERT INTO rental (rental_date, inventory_id, customer_id, return_date, staff_id) VALUES (NOW(), 1, 1, NULL, 1);


-- 6. Create personalized role for a customer
-- First, find a customer with rental and payment history:
SELECT c.customer_id, c.first_name, c.last_name FROM customer c JOIN rental r ON c.customer_id = r.customer_id JOIN payment p ON c.customer_id = p.customer_id LIMIT 1;
-- Create the role :
CREATE ROLE client_Tommy_Collazo LOGIN PASSWORD 'clientpassword';
GRANT SELECT ON rental TO client_Tommy_Collazo;
GRANT SELECT ON payment TO client_Tommy_Collazo;

-- TASK 3: Implement row-level security
ALTER TABLE rental ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment ENABLE ROW LEVEL SECURITY;

CREATE POLICY rental_client_policy ON rental
FOR SELECT
TO client_Tommy_Collazo
USING (customer_id = 459);

CREATE POLICY payment_client_policy ON payment
FOR SELECT
TO client_Tommy_Collazo
USING (customer_id = 459);

SELECT * FROM rental;
SELECT * FROM payment;
