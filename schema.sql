-- schema.sql
DROP TABLE IF EXISTS trips;
DROP TABLE IF EXISTS zones;
DROP TABLE IF EXISTS riders;
DROP TABLE IF EXISTS drivers;

CREATE TABLE drivers (
    driver_id       INT PRIMARY KEY,
    city            VARCHAR(50) NOT NULL,
    vehicle_type    VARCHAR(20) NOT NULL CHECK (vehicle_type IN ('bike', 'auto', 'cab')),
    joined_at       DATE NOT NULL,
    rating          NUMERIC(3,2) CHECK (rating BETWEEN 1.00 AND 5.00)
);

CREATE TABLE riders (
    rider_id        INT PRIMARY KEY,
    city            VARCHAR(50) NOT NULL,
    signup_channel  VARCHAR(30) NOT NULL CHECK (signup_channel IN ('organic', 'referral', 'paid_ad')),
    joined_at       DATE NOT NULL
);

CREATE TABLE zones (
    zone_id         INT PRIMARY KEY,
    zone_name       VARCHAR(80) NOT NULL,
    city            VARCHAR(50) NOT NULL,
    zone_tier       VARCHAR(20) NOT NULL CHECK (zone_tier IN ('CBD', 'residential', 'airport', 'suburb'))
);

CREATE TABLE trips (
    trip_id                 BIGINT PRIMARY KEY,
    rider_id                INT NOT NULL REFERENCES riders(rider_id),
    driver_id               INT REFERENCES drivers(driver_id),
    pickup_zone_id          INT NOT NULL REFERENCES zones(zone_id),
    dropoff_zone_id         INT NOT NULL REFERENCES zones(zone_id),
    requested_at            TIMESTAMP NOT NULL,
    matched_at              TIMESTAMP,
    pickup_at               TIMESTAMP,
    dropoff_at              TIMESTAMP,
    status                  VARCHAR(25) NOT NULL CHECK (
                                status IN ('completed', 'cancelled_by_rider', 'cancelled_by_driver', 'no_driver_found')
                            ),
    surge_multiplier        NUMERIC(3,2) NOT NULL DEFAULT 1.00,
    estimated_fare          NUMERIC(10,2),
    final_fare              NUMERIC(10,2),
    distance_km             NUMERIC(6,2),
    driver_payout           NUMERIC(10,2)
);