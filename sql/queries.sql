-- ============================================================================
-- Part 5: SQL Data Verification (PostgreSQL)
-- Reference "now": 2026-03-01 00:00
-- Note: Schema & seed data from the assessment are assumed loaded.
-- ============================================================================

-- ============================================================================
-- SECTION 1: REQUIRED QUERIES
-- ============================================================================

-- 1.1 Lists every room with its confirmed booking count and total booked value (0 if none), normalizing status case.
SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COUNT(b.id) AS confirmed_bookings,
    COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
    ON b.room_id = r.id
    AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- 1.2 Finds guests who have more than one booking using GROUP BY and HAVING.
SELECT
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    g.email,
    COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname, g.email
HAVING COUNT(b.id) > 1
ORDER BY booking_count DESC, g.id;

-- 1.3 Finds rooms free for every night from 2026-03-12 to the morning of 2026-03-14 (checkout day frees the room).
SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) <> 'cancelled'
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- 1.4 Calculates total nights booked per room in March 2026 (clamping stays to March and excluding cancelled bookings).
SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COALESCE(SUM(
        CASE WHEN b.id IS NOT NULL THEN
            GREATEST(
                0,
                LEAST(b.checkout, DATE '2026-04-01') - GREATEST(b.checkin, DATE '2026-03-01')
            )
        ELSE 0 END
    ), 0) AS march_2026_nights_booked
FROM rooms r
LEFT JOIN bookings b
    ON b.room_id = r.id
    AND LOWER(b.status) <> 'cancelled'
    AND b.checkin < DATE '2026-04-01'
    AND b.checkout > DATE '2026-03-01'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- ============================================================================
-- SECTION 2: DATA AUDIT QUERIES
-- ============================================================================

-- 2.1 Rooms with NULL or non-positive price_per_night (rooms 5 and 7).
SELECT id, room_number, room_type, price_per_night
FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0;

-- 2.2 Duplicate room_number across different room records (room_number '101' on ids 1 and 6).
SELECT room_number, COUNT(*) AS occurrences, ARRAY_AGG(id ORDER BY id) AS room_ids
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;

-- 2.3 Guests with missing phone numbers, invalid email format, or duplicate case-insensitive email.
SELECT id, firstname, lastname, email, phone
FROM guests
WHERE phone IS NULL
   OR email !~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
   OR LOWER(email) IN (
       SELECT LOWER(email) FROM guests GROUP BY LOWER(email) HAVING COUNT(*) > 1
   );

-- 2.4 Bookings with invalid date ranges (checkout <= checkin) or created_at after checkin.
SELECT id, room_id, guest_id, checkin, checkout, created_at, totalprice
FROM bookings
WHERE checkout <= checkin
   OR created_at::date > checkin;

-- 2.5 Overlapping active bookings on the same room (double-booking on room_id 1: bookings 1 and 2).
SELECT
    b1.id AS booking_1_id,
    b2.id AS booking_2_id,
    b1.room_id,
    b1.checkin AS b1_checkin,
    b1.checkout AS b1_checkout,
    b2.checkin AS b2_checkin,
    b2.checkout AS b2_checkout
FROM bookings b1
JOIN bookings b2
    ON b1.room_id = b2.room_id
   AND b1.id < b2.id
   AND LOWER(b1.status) <> 'cancelled'
   AND LOWER(b2.status) <> 'cancelled'
   AND b1.checkin < b2.checkout
   AND b1.checkout > b2.checkin;

-- 2.6 Bookings referencing non-existent rooms or non-existent guests (orphan foreign keys).
SELECT b.id AS booking_id, b.room_id, b.guest_id,
       CASE WHEN r.id IS NULL THEN 'Missing room' END AS room_issue,
       CASE WHEN g.id IS NULL THEN 'Missing guest' END AS guest_issue
FROM bookings b
LEFT JOIN rooms r ON r.id = b.room_id
LEFT JOIN guests g ON g.id = b.guest_id
WHERE r.id IS NULL OR g.id IS NULL;

-- 2.7 Bookings with non-canonical status casing or totalprice mismatch vs (nights * price_per_night).
SELECT
    b.id AS booking_id,
    b.status,
    b.checkin,
    b.checkout,
    (b.checkout - b.checkin) AS nights,
    r.price_per_night,
    (b.checkout - b.checkin) * r.price_per_night AS expected_total,
    b.totalprice AS actual_total
FROM bookings b
LEFT JOIN rooms r ON r.id = b.room_id
WHERE b.status NOT IN ('confirmed', 'cancelled')
   OR (r.price_per_night IS NOT NULL AND b.totalprice <> (b.checkout - b.checkin) * r.price_per_night);

-- 2.8 Payment anomalies: orphan booking_id, duplicate captured charges, overpayment, payment on cancelled booking, depositpaid=TRUE with failed payment, and payment before booking created_at.
SELECT
    p.id AS payment_id,
    p.booking_id,
    p.amount,
    p.status AS payment_status,
    p.paid_at,
    b.totalprice AS booking_total,
    b.depositpaid,
    b.status AS booking_status,
    b.created_at AS booking_created_at
FROM payments p
LEFT JOIN bookings b ON b.id = p.booking_id
WHERE b.id IS NULL
   OR (LOWER(b.status) = 'cancelled' AND p.status = 'captured')
   OR (b.depositpaid = TRUE AND p.status = 'failed')
   OR p.paid_at < b.created_at
   OR p.amount > b.totalprice
   OR p.booking_id IN (
       SELECT booking_id FROM payments WHERE status = 'captured' GROUP BY booking_id HAVING COUNT(*) > 1
   );

-- 2.9 Messages referencing non-existent guests (orphan guest_id 99 on message 3).
SELECT m.id AS message_id, m.guest_id, m.subject
FROM messages m
LEFT JOIN guests g ON g.id = m.guest_id
WHERE g.id IS NULL;
