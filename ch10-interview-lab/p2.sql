-- double-booked rooms (half-open stays)
SELECT a.room_no, a.guest AS guest_a, b.guest AS guest_b,
       GREATEST(a.check_in, b.check_in)   AS overlap_from,
       LEAST(a.check_out, b.check_out)    AS overlap_to
FROM lab.bookings a
JOIN lab.bookings b
  ON  b.room_no    = a.room_no
  AND b.booking_id > a.booking_id          -- each pair once, never a row with itself
  AND a.check_in   < b.check_out
  AND b.check_in   < a.check_out
ORDER BY a.room_no, a.booking_id;
