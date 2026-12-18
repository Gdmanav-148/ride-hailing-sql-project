-- analysis.sql
WITH trip_enriched AS (
    SELECT
        t.*,
        z.zone_name AS pickup_zone,
        z.zone_tier,
        EXTRACT(HOUR FROM t.requested_at) AS req_hour,
        EXTRACT(EPOCH FROM (t.matched_at - t.requested_at)) / 60.0 AS match_wait_mins,
        CASE WHEN t.status = 'completed' THEN 1 ELSE 0 END AS is_completed,
        CASE WHEN t.status = 'no_driver_found' THEN 1 ELSE 0 END AS is_unfulfilled,
        CASE WHEN t.status = 'cancelled_by_rider' THEN 1 ELSE 0 END AS is_rider_cancel
    FROM trips t
    JOIN zones z ON t.pickup_zone_id = z.zone_id
)
-- Query 1: Fulfillment & cancellation breakdown by zone and hour
SELECT
    pickup_zone,
    zone_tier,
    req_hour,
    COUNT(*) AS total_requests,
    ROUND(100.0 * AVG(is_completed), 2) AS completion_pct,
    ROUND(100.0 * AVG(is_unfulfilled), 2) AS unfulfilled_pct,
    ROUND(100.0 * AVG(is_rider_cancel), 2) AS rider_cancel_pct,
    ROUND(AVG(match_wait_mins)::NUMERIC, 2) AS avg_match_wait_mins
FROM trip_enriched
GROUP BY pickup_zone, zone_tier, req_hour
ORDER BY unfulfilled_pct DESC, total_requests DESC;