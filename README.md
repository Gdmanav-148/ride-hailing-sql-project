# Ride-Hailing Marketplace SQL Analysis (SQL Server / T-SQL)

End-to-end T-SQL project built in SQL Server 2022 (`localhost\SQLEXPRESS`) and SSMS 22 to audit marketplace fulfillment, rider churn loops, driver payout concentration, and surge pricing elasticity.

## Repository Structure
- `schema.sql` — Relational tables (`drivers`, `riders`, `zones`, `trips`) with `CHECK` and `FOREIGN KEY` constraints.
- `seed.sql` — Sample dataset covering completed trips, `no_driver_found`, cancellations, and surge events.
- `checks.sql` — Data-quality assertions (timestamp ordering, completed-trip completeness, surge bounds).
- `analysis.sql` — Core analytical queries (`DATEPART`, `DATEDIFF`, `LAG`/`LEAD`, `NTILE`).
- `outputs.sql` — Labeled batch script to reproduce all four result grids.
- `outputs.png` — Screenshot of verified SSMS query outputs.

## Key Findings
- **Peak fulfillment gap:** `Airport Terminal` at hour `8` recorded `0.00%` completion and `50.00%` unfulfilled requests, while `Downtown Core` at hour `18` showed `100.00%` rider cancellation on low volume.
- **Churn-loop risk:** Rider `1004` (`trip_id = 5`) hit consecutive failures (`no_driver_found` -> `cancelled_by_driver`) and was flagged `at_risk_or_churned`.
- **Payout concentration:** In the sample completed rides, the top driver quartile accounted for `45.95%` of total payout (`748.00`), and the top two tiers combined for `89.19%`.
- **Surge tipping point:** Completion stayed at `100.00%` up to `1.50x` surge, then dropped to `25.00%` at `1.51x+` as average pickup wait rose from `6.00` to `16.00` minutes.

## How to Run
1. Create and select `ride_hailing_proj` in SSMS 22.
2. Execute `schema.sql`, then `seed.sql`.
3. Run `checks.sql` to verify `0` anomaly rows.
4. Execute `analysis.sql` or `outputs.sql`.

![SSMS Query Outputs](outputs.png)