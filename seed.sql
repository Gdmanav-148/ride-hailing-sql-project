-- seed.sql
INSERT INTO zones (zone_id, zone_name, city, zone_tier) VALUES
(1, 'Downtown Core', 'Bengaluru', 'CBD'),
(2, 'Tech Park', 'Bengaluru', 'CBD'),
(3, 'Airport Terminal', 'Bengaluru', 'airport'),
(4, 'Indiranagar', 'Bengaluru', 'residential'),
(5, 'Outer Ring Suburb', 'Bengaluru', 'suburb');

INSERT INTO drivers (driver_id, city, vehicle_type, joined_at, rating) VALUES
(101, 'Bengaluru', 'cab',  '2025-01-10', 4.85),
(102, 'Bengaluru', 'auto', '2025-02-14', 4.60),
(103, 'Bengaluru', 'cab',  '2025-03-01', 4.92),
(104, 'Bengaluru', 'bike', '2025-04-20', 4.50);

INSERT INTO riders (rider_id, city, signup_channel, joined_at) VALUES
(1001, 'Bengaluru', 'organic',  '2025-05-01'),
(1002, 'Bengaluru', 'paid_ad',  '2025-05-03'),
(1003, 'Bengaluru', 'referral', '2025-05-05'),
(1004, 'Bengaluru', 'organic',  '2025-05-10');

INSERT INTO trips VALUES
-- Completed trips
(1, 1001, 101, 1, 4, '2026-11-01 08:00:00', '2026-11-01 08:02:00', '2026-11-01 08:06:00', '2026-11-01 08:28:00', 'completed', 1.00, 220.00, 220.00, 9.5, 176.00),
(2, 1002, 102, 2, 3, '2026-11-01 09:15:00', '2026-11-01 09:18:00', '2026-11-01 09:27:00', '2026-11-01 10:05:00', 'completed', 1.50, 610.00, 630.00, 28.0, 504.00),
(3, 1003, 103, 3, 1, '2026-11-01 18:10:00', '2026-11-01 18:15:00', '2026-11-01 18:26:00', '2026-11-01 19:12:00', 'completed', 1.75, 850.00, 880.00, 32.4, 704.00),
-- Rider 1004 hits two consecutive failures (churn-loop candidate)
(4, 1004, NULL, 3, 4, '2026-11-02 08:30:00', NULL, NULL, NULL, 'no_driver_found', 1.80, 740.00, NULL, NULL, NULL),
(5, 1004, 104, 3, 4, '2026-11-02 08:42:00', '2026-11-02 08:44:00', NULL, NULL, 'cancelled_by_driver', 1.80, 740.00, NULL, NULL, NULL),
-- Rider 1002 cancels after long wait under surge
(6, 1002, 101, 1, 5, '2026-11-03 18:30:00', '2026-11-03 18:33:00', NULL, NULL, 'cancelled_by_rider', 1.60, 410.00, NULL, NULL, NULL),
-- Suburb completed trip
(7, 1001, 102, 5, 2, '2026-11-05 10:00:00', '2026-11-05 10:04:00', '2026-11-05 10:09:00', '2026-11-05 10:35:00', 'completed', 1.10, 300.00, 305.00, 14.2, 244.00);