USE ride_hailing_proj;
GO

-- 1. Zone & Hour Funnel
WITH trip_enriched AS (
    SELECT
        t.*,
        z.zone_name AS pickup_zone,
        z.zone_tier,
        DATEPART(HOUR, t.requested_at) AS req_hour,
        DATEDIFF(SECOND, t.requested_at, t.matched_at) / 60.0 AS match_wait_mins,
        CASE WHEN t.status = 'completed' THEN 1.0 ELSE 0.0 END AS is_completed,
        CASE WHEN t.status = 'no_driver_found' THEN 1.0 ELSE 0.0 END AS is_unfulfilled,
        CASE WHEN t.status = 'cancelled_by_rider' THEN 1.0 ELSE 0.0 END AS is_rider_cancel
    FROM dbo.trips t
    JOIN dbo.zones z ON t.pickup_zone_id = z.zone_id
)
SELECT
    N'Q1_zone_hour_funnel' AS query_name,
    pickup_zone,
    zone_tier,
    req_hour,
    COUNT(*) AS total_requests,
    CAST(100.0 * AVG(is_completed) AS DECIMAL(5,2)) AS completion_pct,
    CAST(100.0 * AVG(is_unfulfilled) AS DECIMAL(5,2)) AS unfulfilled_pct,
    CAST(100.0 * AVG(is_rider_cancel) AS DECIMAL(5,2)) AS rider_cancel_pct,
    CAST(AVG(match_wait_mins) AS DECIMAL(6,2)) AS avg_match_wait_mins
FROM trip_enriched
GROUP BY pickup_zone, zone_tier, req_hour
ORDER BY unfulfilled_pct DESC, total_requests DESC;

-- 2. Consecutive Failed Requests & 14-Day Retention
WITH seq AS (
    SELECT
        rider_id,
        trip_id,
        requested_at,
        status,
        LAG(status) OVER (PARTITION BY rider_id ORDER BY requested_at, trip_id) AS prev_status,
        LEAD(requested_at) OVER (PARTITION BY rider_id ORDER BY requested_at, trip_id) AS next_req_at
    FROM dbo.trips
)
SELECT
    N'Q2_churn_loop' AS query_name,
    rider_id,
    trip_id,
    requested_at,
    prev_status,
    status AS current_status,
    CASE
        WHEN next_req_at IS NULL OR next_req_at > DATEADD(DAY, 14, requested_at)
        THEN 'at_risk_or_churned'
        ELSE 'retained'
    END AS retention_flag
FROM seq
WHERE status <> 'completed'
  AND prev_status IS NOT NULL
  AND prev_status <> 'completed';

-- 3. Driver Earnings Quartiles
WITH driver_stats AS (
    SELECT
        d.driver_id,
        d.vehicle_type,
        COUNT(*) AS completed_trips,
        SUM(t.driver_payout) AS total_payout,
        SUM(t.distance_km) AS total_km
    FROM dbo.trips t
    JOIN dbo.drivers d ON t.driver_id = d.driver_id
    WHERE t.status = 'completed'
    GROUP BY d.driver_id, d.vehicle_type
),
tiered AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY total_payout DESC, driver_id) AS earnings_quartile,
        SUM(total_payout) OVER () AS network_payout
    FROM driver_stats
)
SELECT
    N'Q3_driver_quartiles' AS query_name,
    earnings_quartile,
    COUNT(*) AS driver_count,
    CAST(AVG(CAST(completed_trips AS DECIMAL(10,2))) AS DECIMAL(6,2)) AS avg_completed_trips,
    CAST(AVG(total_payout) AS DECIMAL(10,2)) AS avg_payout,
    CAST(100.0 * SUM(total_payout) / NULLIF(MAX(network_payout), 0) AS DECIMAL(5,2)) AS payout_share_pct
FROM tiered
GROUP BY earnings_quartile
ORDER BY earnings_quartile;

-- 4. Surge Pricing Elasticity
WITH surge_buckets AS (
    SELECT
        trip_id,
        status,
        CASE
            WHEN surge_multiplier = 1.00 THEN '1.00x (Base)'
            WHEN surge_multiplier <= 1.25 THEN '1.01x - 1.25x'
            WHEN surge_multiplier <= 1.50 THEN '1.26x - 1.50x'
            ELSE '1.51x+'
        END AS surge_tier,
        CAST(DATEDIFF(SECOND, requested_at, pickup_at) / 60.0 AS DECIMAL(8,2)) AS pickup_wait_mins
    FROM dbo.trips
)
SELECT
    N'Q4_surge_elasticity' AS query_name,
    surge_tier,
    COUNT(*) AS total_requests,
    CAST(100.0 * AVG(CASE WHEN status = 'completed' THEN 1.0 ELSE 0.0 END) AS DECIMAL(5,2)) AS completion_pct,
    CAST(100.0 * AVG(CASE WHEN status = 'cancelled_by_rider' THEN 1.0 ELSE 0.0 END) AS DECIMAL(5,2)) AS rider_cancel_pct,
    CAST(AVG(pickup_wait_mins) AS DECIMAL(6,2)) AS avg_pickup_wait_mins
FROM surge_buckets
GROUP BY surge_tier
ORDER BY surge_tier;
GO