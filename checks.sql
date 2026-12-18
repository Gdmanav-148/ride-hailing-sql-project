-- checks.sql
-- 1. Timestamp order check for completed trips
SELECT trip_id
FROM trips
WHERE status = 'completed'
  AND NOT (requested_at <= matched_at AND matched_at <= pickup_at AND pickup_at <= dropoff_at);

-- 2. Completed trips must have driver, fare, and distance
SELECT trip_id
FROM trips
WHERE status = 'completed'
  AND (driver_id IS NULL OR COALESCE(final_fare, 0) <= 0 OR COALESCE(distance_km, 0) <= 0);

-- 3. Surge sanity bounds
SELECT trip_id, surge_multiplier
FROM trips
WHERE surge_multiplier < 1.00 OR surge_multiplier > 5.00;