USE hotel_management;

CREATE TABLE users(
	user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(20),
    mail_id VARCHAR(100),
    billing_address VARCHAR(255)
);

CREATE TABLE bookings(
	booking_id VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME,
    room_no VARCHAR(50),
    user_id VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE items(
	item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10,2)
);

CREATE TABLE booking_commercials(
	id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date DATETIME,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10,2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);


INSERT INTO users (user_id, name, phone_number, mail_id, billing_address) VALUES
('21wrcxuy-67erfn', 'John Doe', '9700000001', 'john.doe@example.com', '11, Street X, Delhi'),
('98sdhf8s-h39sd2', 'Alice Brown', '9700000002', 'alice.brown@example.com', '22, Park Road, Mumbai'),
('a7sd8f7a-8as7d8', 'Michael Smith', '9700000003', 'michael.smith@example.com', '99, Lake View, Chennai'),
('98qwe87d-asd897', 'Sophia Wilson', '9700000004', 'sophia.wilson@example.com', '44, Ocean Drive, Hyderabad'),
('kj98as7d-8as7df', 'David Miller', '9700000005', 'david.miller@example.com', '101, MG Road, Bangalore');

INSERT INTO bookings (booking_id, booking_date, room_no, user_id) VALUES
('bk-09f3e-95hj', '2021-09-23 07:36:48', 'rm-101', '21wrcxuy-67erfn'),
('bk-88fh4-hf88', '2021-11-11 16:22:10', 'rm-102', '98sdhf8s-h39sd2'),
('bk-q034-q4o0', '2021-10-05 12:10:55', 'rm-103', 'a7sd8f7a-8as7d8'),
('bk-55sdf-33ff', '2021-11-29 18:45:05', 'rm-104', '98qwe87d-asd897'),
('bk-90f3e-ad87', '2021-09-13 09:15:20', 'rm-105', 'kj98as7d-8as7df');


INSERT INTO items (item_id, item_name, item_rate) VALUES
('itm-a9e8-q8fu', 'Tawa Paratha', 18),
('itm-a07vh-aer8', 'Mix Veg Curry', 89),
('itm-w978-23u4', 'Butter Naan', 35),
('itm-lk98-23ff', 'Paneer Tikka', 150),
('itm-p09f-45fg', 'Cold Coffee', 90);


INSERT INTO booking_commercials (id, booking_id, bill_id, bill_date, item_id, item_quantity) VALUES
('q34r-3q4o8-q34u', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a9e8-q8fu', 3),
('q3o4-ahf32-o2u4', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a07vh-aer8', 1),
('134lr-oyfo8-3qk4', 'bk-q034-q4o0', 'bl-34qhd-r7h8', '2021-10-06 10:30:10', 'itm-w978-23u4', 2),
('12kd-32kkd-98df', 'bk-q034-q4o0', 'bl-34qhd-r7h8', '2021-10-06 10:30:10', 'itm-lk98-23ff', 1),
('11kk-44lld-qwe9', 'bk-88fh4-hf88', 'bl-09df7-ty8u', '2021-11-11 17:05:00', 'itm-p09f-45fg', 2),
('81jd-91mdl-sd01', 'bk-55sdf-33ff', 'bl-998hh-pp11', '2021-11-29 20:10:30', 'itm-a9e8-q8fu', 5),
('12jd-22mds-aa02', 'bk-55sdf-33ff', 'bl-998hh-pp11', '2021-11-29 20:10:30', 'itm-a07vh-aer8', 2),
('1sd9-qwei9-99sl', 'bk-90f3e-ad87', 'bl-22jkd-pp22', '2021-09-13 11:00:12', 'itm-lk98-23ff', 1),
('1ads-18hs3-ty88', 'bk-90f3e-ad87', 'bl-22jkd-pp22', '2021-09-13 11:00:12', 'itm-a9e8-q8fu', 4);


-- 1. For every user, get user_id and last booked room_no

SELECT 
    b.user_id,
    b.room_no
FROM bookings b
INNER JOIN (
    SELECT user_id, MAX(booking_date) AS last_booking
    FROM bookings
    GROUP BY user_id
) x 
ON b.user_id = x.user_id AND b.booking_date = x.last_booking;


-- 2. booking_id and total billing amount for bookings in November 2021

SELECT bc.booking_id,SUM(bc.item_quantity * i.item_rate) AS total_rate 
FROM booking_commercials bc JOIN items i
ON bc.item_id = i.item_id 
WHERE MONTH(bc.bill_date) = 11
AND YEAR(bc.bill_date) = 2021
GROUP BY bc.booking_id;

-- 3. bill_id and bill amount for bills in Oct 2021 with bill > 1000

SELECT 
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 10
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.bill_id
HAVING bill_amount > 1000;


-- Most ordered & Least ordered item of each month in 2021

WITH monthly_totals AS (
    SELECT 
        MONTH(bc.bill_date) AS month,
        bc.item_id,
        SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY MONTH(bc.bill_date), bc.item_id
),
max_min AS (
    SELECT 
        month,
        MAX(total_qty) AS max_qty,
        MIN(total_qty) AS min_qty
    FROM monthly_totals
    GROUP BY month
)
SELECT 
    mt.month,
    mt.item_id,
    mt.total_qty,
    CASE 
        WHEN mt.total_qty = mm.max_qty THEN 'Most Ordered'
        WHEN mt.total_qty = mm.min_qty THEN 'Least Ordered'
    END AS category
FROM monthly_totals mt
JOIN max_min mm ON mt.month = mm.month
WHERE mt.total_qty IN (mm.max_qty, mm.min_qty)
ORDER BY mt.month;

-- 5. Customers with second-highest bill value per month (2021)

WITH monthly_bills AS (
    SELECT 
        MONTH(bc.bill_date) AS month,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS total_bill
    FROM booking_commercials bc
    JOIN bookings b ON bc.booking_id = b.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY MONTH(bc.bill_date), b.user_id
),
ranked AS (
    SELECT
        month,
        user_id,
        total_bill,
        DENSE_RANK() OVER (PARTITION BY month ORDER BY total_bill DESC) AS bill_rank
    FROM monthly_bills
)
SELECT month, user_id, total_bill
FROM ranked
WHERE bill_rank = 2;



