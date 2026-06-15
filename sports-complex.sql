-- Create database
CREATE DATABASE sports_complex;
USE sports_complex;

-- Create table members
CREATE TABLE Members (
    member_id       INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    phone           VARCHAR(15),
    membership_type ENUM('basic', 'premium', 'vip') DEFAULT 'basic',
    join_date       DATE NOT NULL DEFAULT (CURRENT_DATE),
    status          ENUM('active', 'inactive') DEFAULT 'active'
);

-- Create table rooms
CREATE TABLE Rooms (
    room_id        INT AUTO_INCREMENT PRIMARY KEY,
    room_name      VARCHAR(100) NOT NULL,
    sport_type     VARCHAR(50)  NOT NULL,
    capacity       INT NOT NULL,
    price_per_hour DECIMAL(8,2) NOT NULL,
    status         ENUM('available', 'booked', 'maintenance')
                   DEFAULT 'available'
);

-- Create table bookings
CREATE TABLE Bookings (
    booking_id     INT AUTO_INCREMENT PRIMARY KEY,
    member_id      INT NOT NULL,
    room_id        INT NOT NULL,
    start_time     DATETIME NOT NULL,
    end_time       DATETIME NOT NULL,
    total_amount   DECIMAL(10,2),
    payment_status ENUM('pending', 'paid', 'refunded') DEFAULT 'pending',
    booking_status ENUM('confirmed', 'cancelled', 'completed')
                   DEFAULT 'confirmed',
    created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,

    -- Foreign keys linking to parent tables
    CONSTRAINT fk_member FOREIGN KEY (member_id)
        REFERENCES Members(member_id) ON DELETE RESTRICT,
    CONSTRAINT fk_room   FOREIGN KEY (room_id)
        REFERENCES Rooms(room_id)   ON DELETE RESTRICT,

    -- Prevent end_time from being before start_time
    CONSTRAINT chk_time  CHECK (end_time > start_time)
);

INSERT INTO Members (name, email, phone, membership_type) VALUES
  ('Rahul Sharma',  'rahul@gmail.com',  '9876543210', 'premium'),
  ('Priya Patel',   'priya@gmail.com',  '9823456781', 'basic'),
  ('Arjun Mehta',   'arjun@gmail.com',  '9812345672', 'vip'),
  ('Sneha Kulkarni','sneha@gmail.com',  '9834567893', 'basic'),
  ('Rohan Desai',   'rohan@gmail.com',  '9845678904', 'premium');
SELECT * FROM Members;

INSERT INTO Rooms (room_name, sport_type, capacity, price_per_hour) VALUES
  ('Court A',      'Badminton',  4,  300.00),
  ('Court B',      'Badminton',  4,  300.00),
  ('Turf 1',       'Football',  22,  800.00),
  ('Table Tennis', 'Table Tennis', 2, 150.00),
  ('Pool Lane',    'Swimming',   1,  500.00);
SELECT * FROM Rooms;

INSERT INTO Bookings (member_id, room_id, start_time, end_time, total_amount, payment_status, booking_status) VALUES
  (1, 1, '2024-06-10 08:00:00', '2024-06-10 10:00:00', 600.00,  'paid',    'completed'),
  (2, 3, '2024-06-10 09:00:00', '2024-06-10 10:00:00', 800.00,  'paid',    'completed'),
  (3, 5, '2024-06-11 07:00:00', '2024-06-11 08:00:00', 500.00,  'paid',    'completed'),
  (4, 2, '2024-06-12 17:00:00', '2024-06-12 18:00:00', 300.00,  'pending', 'confirmed'),
  (5, 4, '2024-06-12 18:00:00', '2024-06-12 19:00:00', 150.00,  'pending', 'confirmed'),
  (1, 3, '2024-06-13 10:00:00', '2024-06-13 12:00:00', 1600.00, 'paid',    'completed'),
  (3, 1, '2024-06-14 08:00:00', '2024-06-14 09:00:00', 300.00,  'refunded','cancelled');
SELECT * FROM Bookings;

-- Q1 — All bookings with member name & room name
SELECT
    b.booking_id,
    m.name         AS member_name,
    r.room_name,
    r.sport_type,
    b.start_time,
    b.end_time,
    b.total_amount,
    b.payment_status,
    b.booking_status
FROM Bookings b
JOIN Members m ON b.member_id = m.member_id
JOIN Rooms    r ON b.room_id   = r.room_id
ORDER BY b.start_time;

-- Q2 — Only confirmed & paid bookings
SELECT b.booking_id,
       m.name            AS member_name,
	   b.start_time,
       b.total_amount
FROM bookings b
JOIN members m ON b.member_id = m.member_id
WHERE b.payment_status = 'paid'
AND b.booking_status != 'cancelled'
ORDER BY b.total_amount desc;

-- Q3 — Total bookings per member
SELECT m.name                AS member_name,
	   COUNT(b.booking_id)   AS total_bookings,
       SUM(b.total_amount)   AS total_spent
FROM members m
LEFT JOIN bookings b 
ON m.member_id = b.member_id
GROUP BY m.name
ORDER BY total_spent DESC;

-- Q4 — Members who never booked 
SELECT m.name             AS member_name,
       m.email,
       m.phone
FROM members m 
LEFT JOIN bookings b
ON m.member_id = b.booking_id
WHERE booking_id IS NULL;

-- Q5 — Duration & cost of each booking
SELECT
    m.name                                            AS member_name,
    r.room_name,
    r.price_per_hour,
    TIMESTAMPDIFF(MINUTE, b.start_time, b.end_time) / 60.0
                                                      AS hours_booked,
    b.total_amount
FROM Bookings b
JOIN Members m ON b.member_id = m.member_id
JOIN Rooms    r ON b.room_id   = r.room_id
ORDER BY hours_booked DESC;

----------------------------------------------------------------------------
-- Part A — Views
----------------------------------------------------------------------------
-- View 1 — Full booking details
CREATE VIEW vw_booking_details AS
SELECT
    b.booking_id,
    m.name              AS member_name,
    m.membership_type,
    r.room_name,
    r.sport_type,
    r.price_per_hour,
    b.start_time,
    b.end_time,
    TIMESTAMPDIFF(MINUTE, b.start_time, b.end_time) / 60.0
                        AS hours_booked,
    b.total_amount,
    b.payment_status,
    b.booking_status,
    b.created_at
FROM Bookings b
JOIN Members m ON b.member_id = m.member_id
JOIN Rooms    r ON b.room_id   = r.room_id;
SELECT * FROM vw_booking_details;

-- View 2 — Active confirmed bookings only
CREATE VIEW vw_active_bookings AS
SELECT
    b.booking_id,
    m.name         AS member_name,
    r.room_name,
    r.sport_type,
    b.start_time,
    b.end_time,
    b.total_amount,
    b.payment_status
FROM Bookings b
JOIN Members m ON b.member_id = m.member_id
JOIN Rooms    r ON b.room_id   = r.room_id
WHERE b.booking_status = 'confirmed';
SELECT * FROM vw_active_bookings;

 -- View 3 — Member spending summary
CREATE VIEW vw_member_summary AS
SELECT
    m.member_id,
    m.name                             AS member_name,
    m.membership_type,
    COUNT(b.booking_id)              AS total_bookings,
    COALESCE(SUM(b.total_amount), 0) AS total_spent,
    COALESCE(SUM(
        CASE WHEN b.booking_status = 'cancelled'
             THEN 1 ELSE 0 END), 0)  AS cancellations
FROM Members m
LEFT JOIN Bookings b ON m.member_id = b.member_id
GROUP BY m.member_id, m.name, m.membership_type;      
SELECT * FROM vw_member_summary;

------------------------------------------------------------------------------------
-- Part B — Analytics queries
------------------------------------------------------------------------------------
-- A1 — Total revenue & bookings per room
SELECT r.room_name,
       r.sport_type,
       COUNT(b.booking_id)      AS total_bookings,
       SUM(b.total_amount)      AS total_revenune,
       SUM(TIMESTAMPDIFF(MINUTE, b.start_time, b.end_time)) / 60.0   AS total_hours_used
FROM rooms r
LEFT JOIN bookings b
ON r.room_id = b.room_id
AND b.booking_status != 'cancelled'
GROUP BY r.room_id, r.room_name
ORDER BY total_revenune DESC;

-- A2 — Revenue by payment status
SELECT payment_status,
       COUNT(*)            AS num_bookings,
       SUM(total_amount)   AS total_revenune
FROM bookings 
GROUP BY payment_status
ORDER BY total_revenune DESC;

-- A3 — Busiest booking hours of the day
SELECT
    HOUR(start_time)      AS hour_of_day,
    COUNT(*)              AS num_bookings,
    SUM(total_amount)     AS revenue
FROM Bookings
WHERE booking_status != 'cancelled'
GROUP BY HOUR(start_time)
ORDER BY num_bookings DESC;
       
-- A4 — Top spenders (from view)
SELECT
    member_name,
    membership_type,
    total_bookings,
    total_spent,
    cancellations,
    ROUND(total_spent / NULLIF(total_bookings, 0), 2)
                       AS avg_spend_per_booking
FROM vw_member_summary
ORDER BY total_spent DESC;

-- A5 — CASE WHEN: booking category report
SELECT
    member_name,
    total_spent,
    CASE
        WHEN total_spent >= 2000 THEN 'High Value'
        WHEN total_spent >= 500  THEN 'Mid Value'
        WHEN total_spent >  0    THEN 'Low Value'
        ELSE                          'No Bookings'
    END                        AS customer_segment
FROM vw_member_summary
ORDER BY total_spent DESC;

-------------------------------------------------------------------------------------
-- Procedure 
-------------------------------------------------------------------------------------
-- 1 — Make a booking
-- Checks room availability, calculates cost, and inserts the booking in one call.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_make_booking $$

CREATE PROCEDURE sp_make_booking (
    IN  p_member_id INT,
    IN  p_room_id   INT,
    IN  p_start     DATETIME,
    IN  p_end       DATETIME,
    OUT p_message   VARCHAR(255)
)
proc: BEGIN

    DECLARE v_price     DECIMAL(8,2);
    DECLARE v_hours     DECIMAL(6,2);
    DECLARE v_amount    DECIMAL(10,2);
    DECLARE v_conflicts INT DEFAULT 0;
    DECLARE v_room_ok   INT DEFAULT 0;

    -- Validate time range
    IF p_end <= p_start THEN
        SET p_message = 'ERROR: End time must be after start time.';
        LEAVE proc;
    END IF;

    -- Check room exists and is not under maintenance
    SELECT COUNT(*)
    INTO v_room_ok
    FROM Rooms
    WHERE room_id = p_room_id
      AND status <> 'maintenance';

    IF v_room_ok = 0 THEN
        SET p_message = 'ERROR: Room not found or under maintenance.';
        LEAVE proc;
    END IF;

    -- Check for overlapping confirmed bookings
    SELECT COUNT(*)
    INTO v_conflicts
    FROM Bookings
    WHERE room_id = p_room_id
      AND booking_status = 'confirmed'
      AND start_time < p_end
      AND end_time > p_start;

    IF v_conflicts > 0 THEN
        SET p_message = 'ERROR: Room already booked for this time slot.';
        LEAVE proc;
    END IF;

    -- Get room price
    SELECT price_per_hour
    INTO v_price
    FROM Rooms
    WHERE room_id = p_room_id;

    -- Calculate hours and amount
    SET v_hours  = TIMESTAMPDIFF(MINUTE, p_start, p_end) / 60.0;
    SET v_amount = v_price * v_hours;

    -- Insert booking
    INSERT INTO Bookings (
        member_id,
        room_id,
        start_time,
        end_time,
        total_amount,
        payment_status,
        booking_status
    )
    VALUES (
        p_member_id,
        p_room_id,
        p_start,
        p_end,
        v_amount,
        'pending',
        'confirmed'
    );

    SET p_message = CONCAT(
        'SUCCESS: Booking confirmed. Amount = ₹',
        FORMAT(v_amount, 2)
    );

END proc $$

DELIMITER ;

CALL sp_make_booking(
    2,
    1,
    '2024-06-15 10:00:00',
    '2024-06-15 12:00:00',
    @msg
);
SELECT @msg;
CALL sp_make_booking(3, 1, '2024-06-15 11:00:00', '2024-06-15 13:00:00', @msg);       
SELECT @msg; 

-- Procedure 2 — Cancel booking & calculate fine
-- Cancels a booking and applies a 20% fine if cancelled within 24 hours of start time.
DELIMITER $$
CREATE PROCEDURE sp_cancel_booking(
	IN  p_booking_id INT,
    OUT p_fine       DECIMAL(10,2),
    OUT p_message    VARCHAR(255)
)
proc:BEGIN 
	DECLARE v_start    DATETIME;
    DECLARE v_amount   DECIMAL(10,2);
    DECLARE v_status   VARCHAR(20);
    DECLARE v_hrs_left INT;
    
    -- 1. Fetch the booking
    SELECT start_time, total_amount, booking_status
    INTO v_start, v_amount, v_status
    FROM bookings
    WHERE booking_id = p_booking_id;
    
    -- 2. Guard: can only cancel confirmed bookings
    IF v_status != 'confirmed' THEN
		SET p_fine   = 0;
        SET p_message  = 'ERROR: Only confirmed bookings can be cancelled';
        LEAVE proc;
	END IF;
    
    -- 3. Calculate hours remaining until booking starts
    SET v_hrs_left = TIMESTAMPDIFF(HOUR, NOW(), v_start);
    
    -- 4. Apply fine if within 24 hours
    IF v_hrs_left <= 24 THEN
        SET p_fine = ROUND(v_amount * 0.20, 2);
    ELSE
        SET p_fine = 0.00;
    END IF;

    -- 5. Update booking to cancelled + refunded
    UPDATE Bookings
    SET    booking_status = 'cancelled',
           payment_status = 'refunded'
    WHERE  booking_id = p_booking_id;

    SET p_message = CONCAT(
        'Booking #', p_booking_id,
        ' cancelled. Fine applied: ₹', p_fine
    );
END proc $$

DELIMITER ;

CALL sp_cancel_booking(4, @fine, @msg);
SELECT @fine AS fine_charged, @msg AS result;

-- Procedure 3 — Check room availability
-- Returns all rooms that are free for a requested time slot.
DELIMITER $$
CREATE PROCEDURE sp_check_availability(
	IN p_start   DATETIME,
    IN p_end     DATETIME
)
proc: BEGIN
	SELECT r.room_id,
		   r.room_name,
           r.sport_type,
           r.capacity,
           r.price_per_hour,
           ROUND(
				r.price_per_hour *
                TIMESTAMPDIFF(MINUTE, p_start, p_end) /60.0,2) AS estimated_cost
	FROM rooms r
    WHERE r.status != 'maintenance'
     AND r.room_id NOT IN(
		SELECT room_id
          FROM   Bookings
          WHERE  booking_status = 'confirmed'
            AND  start_time     < p_end
            AND  end_time       > p_start
     )
     ORDER BY r.price_per_hour;
END proc $$

DELIMITER ;             

CALL sp_check_availability(
    '2024-06-20 18:00:00',
    '2024-06-20 20:00:00'
);

DELIMITER $$

------------------------------------------------------------------------
-- Function — Calculate cancellation fine
-------------------------------------------------------------------------
CREATE FUNCTION fn_calculate_fine (
    p_start_time   DATETIME,
    p_total_amount DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_hrs_left INT;
    DECLARE v_fine     DECIMAL(10,2);

    SET v_hrs_left = TIMESTAMPDIFF(HOUR, NOW(), p_start_time);

    SET v_fine = CASE
        WHEN v_hrs_left <= 2  THEN ROUND(p_total_amount * 0.50, 2)  -- 50% within 2 hrs
        WHEN v_hrs_left <= 24 THEN ROUND(p_total_amount * 0.20, 2)  -- 20% within 24 hrs
        ELSE                       0.00                                -- no fine otherwise
    END;

    RETURN v_fine;
END $$

DELIMITER ;

-- Fine for a booking starting in 1 hour, worth ₹800
SELECT fn_calculate_fine(DATE_ADD(NOW(), INTERVAL 1 HOUR), 800) AS fine_for_one_hour;

-- Fine for a booking starting in 10 hours, worth ₹800
SELECT fn_calculate_fine(DATE_ADD(NOW(), INTERVAL 10 HOUR), 800) AS fine_for_ten_hour;

-- Fine for a booking 3 days away, worth ₹800
SELECT fn_calculate_fine(DATE_ADD(NOW(), INTERVAL 3 DAY), 800) AS fine_away;

-------------------------------------------------------------------------------------------
-- Trigger
------------------------------------------------------------------------------------------- 
-- 1 — Auto-update room status on booking
-- Fires after every INSERT into Bookings. Marks the room as booked automatically.
DELIMITER $$

CREATE TRIGGER trg_after_booking_insert
AFTER INSERT ON Bookings
FOR EACH ROW
BEGIN
    -- NEW refers to the row just inserted
    IF NEW.booking_status = 'confirmed' THEN
        UPDATE Rooms
        SET    status = 'booked'
        WHERE  room_id = NEW.room_id;
    END IF;
END $$

DELIMITER ;

-- 2 — Free up room on cancellation
-- Fires after UPDATE on Bookings. When status flips to cancelled, the room becomes available again.
DELIMITER $$

CREATE TRIGGER trg_after_booking_update
AFTER UPDATE ON Bookings
FOR EACH ROW
BEGIN
    -- OLD = row before update, NEW = row after update
    IF  OLD.booking_status  = 'confirmed'
    AND NEW.booking_status  = 'cancelled' THEN

        UPDATE Rooms
        SET    status = 'available'
        WHERE  room_id = NEW.room_id;

    END IF;
END $$

DELIMITER ;

-- 3 — Auto-log all cancellations
-- Every cancellation is recorded in an audit table automatically — no application code needed.
CREATE TABLE Cancellation_Log (
    log_id       INT AUTO_INCREMENT PRIMARY KEY,
    booking_id   INT NOT NULL,
    member_id    INT NOT NULL,
    room_id      INT NOT NULL,
    cancelled_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    fine_amount  DECIMAL(10,2),
    original_amt DECIMAL(10,2)
);

DELIMITER $$

CREATE TRIGGER trg_log_cancellation
AFTER UPDATE ON Bookings
FOR EACH ROW
BEGIN
    IF  OLD.booking_status != 'cancelled'
    AND NEW.booking_status  = 'cancelled' THEN

        INSERT INTO Cancellation_Log
            (booking_id, member_id, room_id, fine_amount, original_amt)
        VALUES (
            NEW.booking_id,
            NEW.member_id,
            NEW.room_id,
            fn_calculate_fine(NEW.start_time, NEW.total_amount),
            NEW.total_amount
        );

    END IF;
END $$

DELIMITER ;

-- Cancel booking #5 via procedure (fires both update triggers)
CALL sp_cancel_booking(5, @fine, @msg);
SELECT @fine, @msg;

-- Confirm the room is now available (Trigger 2 fired)
SELECT room_id, room_name, status FROM Rooms WHERE room_id = 4;

-- Confirm the log entry was written (Trigger 3 fired)
SELECT * FROM Cancellation_Log;

---------------------------------------------------------------------------------
-- Window Function and CTEs
---------------------------------------------------------------------------------
-- Part A — Window functions
-- W1 — Rank members by total spend
SELECT m.name               AS member_name,
       m.membership_type,
       SUM(b.total_amount)  AS total_spent,
       RANK()     OVER(ORDER BY SUM(b.total_amount) DESC) AS spend_rank
FROM members m
JOIN bookings b ON m.member_id = b.member_id
WHERE b.booking_status != 'cancelled'
GROUP BY m.member_id, m.name, m.membership_type
ORDER BY spend_rank;

-- W2 — Running total revenue over time
SELECT booking_id,
       DATE(start_time)                       AS booking_date,
       total_amount,
       SUM(total_amount) OVER (
		   ORDER BY start_time
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       )                                      AS running_total
FROM Bookings
WHERE booking_status != 'cancelled'
  AND payment_status   = 'paid'
ORDER BY start_time;

-- W3 — LAG: compare each booking to member's previous
SELECT
    m.name                                   AS member_name,
    b.start_time,
    b.total_amount,
    LAG(b.total_amount) OVER (
        PARTITION BY b.member_id
        ORDER BY     b.start_time
    )                                        AS prev_booking_amt,
    b.total_amount -
    LAG(b.total_amount, 1, 0) OVER (
        PARTITION BY b.member_id
        ORDER BY     b.start_time
    )                                        AS amt_change
FROM Bookings b
JOIN Members m ON b.member_id = m.member_id
ORDER BY m.member_id, b.start_time;

-- W4 — ROW_NUMBER: each member's booking history numbered
SELECT
    m.name           AS member_name,
    b.start_time,
    r.room_name,
    b.total_amount,
    ROW_NUMBER() OVER (
        PARTITION BY b.member_id
        ORDER BY     b.start_time
    )                AS booking_number
FROM Bookings b
JOIN Members m ON b.member_id = m.member_id
JOIN Rooms    r ON b.room_id   = r.room_id
ORDER BY m.member_id, b.start_time;

-- Part B — CTEs (Common Table Expressions)
-- C1 — Multi-step revenue report using CTEs
WITH
-- Step 1: total revenue per room
room_revenue AS (
    SELECT
        room_id,
        COUNT(*)         AS bookings,
        SUM(total_amount) AS revenue
    FROM  Bookings
    WHERE booking_status != 'cancelled'
    GROUP BY room_id
),

-- Step 2: overall totals for percentage calculation
totals AS (
    SELECT
        SUM(revenue)  AS grand_total,
        SUM(bookings) AS grand_bookings
    FROM room_revenue
)

-- Step 3: join everything together
SELECT
    r.room_name,
    r.sport_type,
    rr.bookings,
    rr.revenue,
    ROUND(rr.revenue  * 100.0 / t.grand_total,    1) AS revenue_pct,
    ROUND(rr.bookings * 100.0 / t.grand_bookings,  1) AS booking_pct
FROM  room_revenue rr
JOIN  Rooms        r  ON rr.room_id = r.room_id
CROSS JOIN totals  t
ORDER BY rr.revenue DESC;

-- C2 — Find each member's first and latest booking
WITH numbered AS (
    SELECT
        b.*,
        m.name AS member_name,
        ROW_NUMBER() OVER (
            PARTITION BY b.member_id ORDER BY b.start_time ASC
        ) AS rn_first,
        ROW_NUMBER() OVER (
            PARTITION BY b.member_id ORDER BY b.start_time DESC
        ) AS rn_last
    FROM Bookings b
    JOIN Members  m ON b.member_id = m.member_id
)
SELECT
    member_name,
    MAX(CASE WHEN rn_first = 1 THEN start_time END) AS first_booking,
    MAX(CASE WHEN rn_last  = 1 THEN start_time END) AS latest_booking,
    COUNT(*)                                             AS total_bookings
FROM  numbered
GROUP BY member_id, member_name
ORDER BY first_booking;

 
    