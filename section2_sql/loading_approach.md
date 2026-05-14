# Incremental Loading Approach: raw_orders

To efficiently manage the raw_orders table at production level, I implemented an Incremental Materialization. This approach minimizes compute costs, run times and prevents any data duplication.

### 1. Watermarking via `updated_at`
 With this approach, the pipeline identifies the latest `updated_at` timestamp in the existing staging table and only extracts rows from the source where `updated_at` is greater than that value.
- Logic: `updated_at > (select max(updated_at) from {{ this }})`
This ensures we don't re-process millions of historical rows daily.

### 2. Handling Hard Duplicates and State Changes
Raw e-commerce data often contains "Soft Duplicates" (multiple rows for the same order ID as its status changes).
- Staging Layer: Before the incremental load, the staging model uses a `row number` window function partitioned by `order_id`. This ensures only the latest version of an order is processed.

### 3. Schema Integrity
To protect downstream models, I set `on_schema_change = 'fail'`. In a production environment with millions of rows - at that high level, an unexpected schema changes can break a lot of dependent dashboards. This setting forces a manual review before the table structure is altered.
I left quite a few commments in the `fact_orders` file in case we need to make any alterations to the schema file and how I'd approach different cases
