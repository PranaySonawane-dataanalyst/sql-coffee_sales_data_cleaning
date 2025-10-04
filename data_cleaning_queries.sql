CREATE DATABASE cafe_sales;

USE cafe_sales;

-- create copy of dataset

CREATE TABLE dataset_copy like dataset_main;

INSERT INTO dataset_copy
SELECT *
FROM dataset_main;

-- before standardization
/*
+-------------------+------+------+
| Field             | Type | Null |
+-------------------+------+------+
| Transaction ID    | TEXT | YES  |
| Item              | TEXT | YES  |
| Quantity          | TEXT | YES  |
| Price Per Unit    | TEXT | YES  |
| Total Spent       | TEXT | YES  |
| Payment Method    | TEXT | YES  |
| Location          | TEXT | YES  |
| Transaction Date  | TEXT | YES  |
+-------------------+------+------+
*/ -- 1.Transaction ID

ALTER TABLE dataset_copy CHANGE `Transaction ID` `Transaction_id` VARCHAR(255) PRIMARY KEY; -- change name,type and make them primary

-- 2.Item

SELECT count(*)
FROM dataset_copy AS dc -- blank = 333
WHERE dc.item = '';

UPDATE dataset_copy -- covert blank into nulls
SET item = NULL
WHERE item = '';

CREATE
TEMPORARY TABLE rate_card AS -- make a rate card table
SELECT DISTINCT dc.item,
                CASE
                    WHEN dc.item = 'Coffee' THEN 2
                    WHEN dc.item = 'Tea' THEN 1.5
                    WHEN dc.item = 'Sandwich' THEN 4
                    WHEN dc.item = 'Salad' THEN 5
                    WHEN dc.item = 'Cake' THEN 3
                    WHEN dc.item = 'Cookie' THEN 1
                    WHEN dc.item = 'Smoothie' THEN 4
                    WHEN dc.item = 'Juice' THEN 3
                END AS rates
FROM dataset_copy AS dc
WHERE dc.item IS NOT NULL
  AND dc.item NOT IN ('UNKNOWN',
                      'ERROR');
ALTER TABLE rate_card MODIFY rates varchar(10);

UPDATE dataset_copy AS dc
JOIN rate_card AS r ON r.rates = dc.price_per_unit -- change unknown,error and null values into item values as per rates
SET dc.item = r.item
WHERE (dc.item IN ('UNKNOWN',
                   'ERROR')
       OR dc.item IS NULL)
  AND dc.price_per_unit IS NOT NULL;


UPDATE dataset_copy
SET item = 'Invalid' -- fill null,unknown and error values into invalid

WHERE item IS NULL
  OR item IN ('unknown',
              'error');

-- 3.Quantity

SELECT count(*)
FROM dataset_copy AS dc -- blank = 138
WHERE dc.quantity = '';

UPDATE dataset_copy -- covert blank into nulls
SET quantity = NULL
WHERE quantity = '';

UPDATE dataset_copy -- fill unknown,error and null values
SET quantity = round((cast(total_spent AS decimal(5, 2))) / (cast(price_per_unit AS decimal(5, 2))), 0)
WHERE (Total_spent NOT IN ("UNKNOWN",
                           "ERROR")
       AND Total_spent IS NOT NULL)
  AND (Quantity IN ("UNKNOWN",
                    "ERROR")
       OR Quantity IS NULL)
  AND (Price_per_unit IS NOT NULL
       AND Price_per_unit NOT IN ("UNKNOWN",
                                  "ERROR"));

UPDATE dataset_copy -- change unknown,error values into 0
SET quantity = 0
WHERE Item = 'invalid'
  AND Quantity IN ('unknown',
                   'error');

UPDATE dataset_copy -- change unknown,error values into 0 for quantity and 0.0 for total_spent
SET quantity = 0,
    total_spent = 0.00
WHERE (Quantity IS NULL
       OR Quantity IN ('unknown',
                       'error'))
  OR (Price_per_unit IS NULL
      OR Price_per_unit IN ('unknown',
                            'error'))
  OR (Total_spent IS NULL
      OR Total_spent IN ('unknown',
                         'error'));

-- 4.Price Per Unit

ALTER TABLE dataset_copy CHANGE `Price Per Unit` Price_per_unit varchar(10); -- change name,type

SELECT count(*)
FROM dataset_copy AS dc -- blank = 179
WHERE dc.Price_per_unit = '';


UPDATE dataset_copy
SET price_per_unit = NULL -- covert blanks into nulls
WHERE price_per_unit = '';

UPDATE dataset_copy -- fill null,unknown and error values
SET price_per_unit = round((cast(total_spent AS decimal(5, 2))) / (cast(quantity AS decimal(5, 2))), 1)
WHERE (Total_spent NOT IN ("UNKNOWN",
                           "ERROR")
       AND Total_spent IS NOT NULL)
  AND (Quantity NOT IN ("UNKNOWN",
                        "ERROR")
       AND Quantity IS NOT NULL)
  AND (Price_per_unit IS NULL
       OR Price_per_unit IN ("UNKNOWN",
                             "ERROR"));

UPDATE dataset_copy AS dc -- change unknown,error and null values into rates values as per item
JOIN rate_card AS r USING(item)
SET dc.price_per_unit = r.rates
WHERE (dc.price_per_unit IN ('UNKNOWN',
                             'ERROR')
       OR dc.price_per_unit IS NULL)
  AND dc.item IS NOT NULL;

UPDATE dataset_copy -- change unknown,error and null values into 0.0 as invalid
SET price_per_unit = 0.0
WHERE Price_per_unit IS NULL
  OR Price_per_unit IN ('unknown',
                        'error');

-- 5.Total Spent

ALTER TABLE dataset_copy CHANGE `Total Spent` Total_spent VARCHAR(10); -- change name,type

SELECT count(*)
FROM dataset_copy AS dc -- blank = 173
WHERE dc.Total_spent = '';

UPDATE dataset_copy -- covert blanks into nulls
SET total_spent = NULL
WHERE total_spent = '';

UPDATE dataset_copy -- fill unknown, error and null values
SET total_spent = round((cast(price_per_unit AS decimal(5, 2))) * (cast(quantity AS decimal(5, 2))), 1)
WHERE (Total_spent IN ("UNKNOWN",
                       "ERROR")
       OR Total_spent IS NULL)
  AND (Quantity NOT IN ("UNKNOWN",
                        "ERROR")
       AND Quantity IS NOT NULL)
  AND (Price_per_unit IS NOT NULL
       AND Price_per_unit NOT IN ("UNKNOWN",
                                  "ERROR"));

UPDATE dataset_copy -- change unknown,error and null values into 0.0 for invalid
SET total_spent = 0.0
WHERE (Total_spent IS NULL
       OR Total_spent IN ('unknown',
                          'error'))
  AND Item = 'invalid';

-- 6.Payment Method

ALTER TABLE dataset_copy CHANGE `Payment Method` Payment_method varchar(20); -- change name,type

SELECT count(*)
FROM dataset_copy AS dc -- blank = 2579
WHERE dc.Payment_method = '';

UPDATE dataset_copy -- convert blanks into nulls
SET payment_method = NULL
WHERE payment_method = '';

SELECT -- find mose use payment_method
 payment_method
FROM dataset_copy AS dc
WHERE dc.payment_method IS NOT NULL
  AND dc.payment_method NOT IN ('unknown',
                                'error')
GROUP BY payment_method
ORDER BY count(*) DESC
LIMIT 1;

UPDATE dataset_copy -- change error,unknown and nulls into most use payment_method wich is digital wallet
SET payment_method = 'Digital Wallet'
WHERE payment_method IS NULL
  OR payment_method IN ('UNKNOWN',
                        'ERROR');

-- 7.Location

SELECT count(*)
FROM dataset_copy AS dc -- blank = 3265
WHERE dc.location = '';

UPDATE dataset_copy -- convert blanks into nulls
SET LOCATION = NULL
WHERE LOCATION = '';

SELECT -- find most common location
 LOCATION
FROM dataset_copy AS dc
WHERE dc.Location IS NOT NULL
  OR dc.location NOT IN ('UNKNOWN',
                         'ERROR')
GROUP BY LOCATION
ORDER BY count(*) DESC
LIMIT 1;

UPDATE dataset_copy -- fill unknown,error and null values into most common location wich is Takeawawy
SET LOCATION = 'Takeaway'
WHERE LOCATION IS NULL
  OR LOCATION IN ('UNKNOWN',
                  'ERROR');

-- 8.Transaction Date

ALTER TABLE dataset_copy CHANGE `Transaction Date` Transaction_date varchar(20); -- change name,type

ALTER TABLE dataset_copy MODIFY Transaction_date DATE;

SELECT count(*)
FROM dataset_copy AS dc -- blank = 159
WHERE dc.Transaction_date = '';

UPDATE dataset_copy -- convert blanks,unknown and errors into nulls
SET transaction_date = NULL
WHERE transaction_date = ''
  OR transaction_date IN ('UNKNOWN',
                          'ERROR');

UPDATE dataset_copy AS dc -- fill null values
JOIN
  (SELECT transaction_id,
          CASE
              WHEN transaction_date IS NULL
                   AND lead(Transaction_date) over(
                                                   ORDER BY Transaction_id) IS NOT NULL
                   AND lag(Transaction_date) over(
                                                  ORDER BY Transaction_id) IS NOT NULL
                   AND (month(lead(transaction_date) over(
                                                          ORDER BY transaction_id)) = month(lag(transaction_date) over(
                                                                                                                       ORDER BY transaction_id))
                        AND day(lead(transaction_date) over(
                                                            ORDER BY transaction_id)) != day(lag(transaction_date) over(
                                                                                                                        ORDER BY transaction_id)))
                   OR (month(lead(transaction_date) over(
                                                         ORDER BY transaction_id)) != month(lag(transaction_date) over(
                                                                                                                       ORDER BY transaction_id))
                       AND day(lead(transaction_date) over(
                                                           ORDER BY transaction_id)) != day(lag(transaction_date) over(
                                                                                                                       ORDER BY transaction_id))) THEN concat(concat(year(lead(transaction_date) over(
                                                                                                                                                                                                      ORDER BY transaction_id)), '-', lpad((month(lead(transaction_date) over(
                                                                                                                                                                                                                                                                              ORDER BY transaction_id))),2, '0')) , '-', lpad(abs((day(lag(transaction_date) OVER (
                                                                                                                                                                                                                                                                                                                                                                   ORDER BY transaction_id)) - day(lead(transaction_date) OVER (
                                                                                                                                                                                                                                                                                                                                                                                                                                ORDER BY transaction_id)))), 2, '0'))
              WHEN Transaction_date IS NULL
                   AND lead(transaction_date) over(
                                                   ORDER BY transaction_id) = lag(transaction_date) over(
                                                                                                         ORDER BY transaction_id) THEN lead(transaction_date) over(
                                                                                                                                                                   ORDER BY transaction_id)
              WHEN transaction_date IS NULL
                   AND month(lead(transaction_date) over(
                                                         ORDER BY transaction_id)) != month(lag(transaction_date) over(
                                                                                                                       ORDER BY transaction_id))
                   AND day(lead(transaction_date) over(
                                                       ORDER BY transaction_id)) = day(lag(transaction_date) over(
                                                                                                                  ORDER BY transaction_id)) THEN lead(transaction_date) over(
                                                                                                                                                                             ORDER BY transaction_id)
              WHEN Transaction_date IS NULL
                   AND lead(Transaction_date) over(
                                                   ORDER BY Transaction_id) IS NULL
                   AND lag(Transaction_date) over(
                                                  ORDER BY Transaction_id) IS NOT NULL THEN lag(Transaction_date) over(
                                                                                                                       ORDER BY Transaction_id)
              WHEN Transaction_date IS NULL
                   AND lag(Transaction_date) over(
                                                  ORDER BY Transaction_id) IS NULL
                   AND lead(Transaction_date) over(
                                                   ORDER BY Transaction_id) IS NOT NULL THEN lead(Transaction_date) over(
                                                                                                                         ORDER BY Transaction_id)
              ELSE Transaction_date
          END AS new_transaction_date
   FROM dataset_copy AS dc) AS sub ON dc.transaction_id = sub.transaction_id
SET dc.transaction_date = sub.new_transaction_date
WHERE dc.transaction_date IS NULL;

-- final structure of dataset

ALTER TABLE dataset_copy MODIFY Transaction_id VARCHAR(20);

ALTER TABLE dataset_copy MODIFY item varchar(10) NOT NULL;

ALTER TABLE dataset_copy MODIFY Quantity int NOT NULL;

ALTER TABLE dataset_copy MODIFY Price_per_unit decimal(5, 1) NOT NULL;

ALTER TABLE dataset_copy MODIFY Total_spent decimal(5, 1) NOT NULL;

ALTER TABLE dataset_copy MODIFY Payment_method varchar(20) NOT NULL;

ALTER TABLE dataset_copy MODIFY LOCATION VARCHAR(20) NOT NULL;

ALTER TABLE dataset_copy MODIFY Transaction_date DATE NOT NULL;

/*
+-------------------+-------------------+------+									
| Field             | Type 				| Null |
+-------------------+-------------------+------+
| Transaction ID    | varchar(20) 		| No   |
| Item              | varchar(10) 		| No   |
| Quantity          | int 				| No   |
| Price Per Unit    | decimal(5,1) 		| No   |
| Total Spent       | decimal(5,1) 		| No   |
| Payment Method    | varchar(20) 		| No   |
| Location          | varchar(20) 		| No   |
| Transaction Date  | date 				| No   |
+-------------------+-------------------+------+
*/