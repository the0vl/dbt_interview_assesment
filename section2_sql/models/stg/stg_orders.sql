{{
    config(
        materialized = 'ephemeral'
    )
}}

-- I would normally setup a sources.yml file and reference the raw_orders table as a source,
-- I would also include a models section in my dbt_project file to set the default materialization for each folder.
-- It would make it easier to set table materializations without having to include the config jinja block at the top. 
-- For simplicity, I'm just referencing the raw_orders model directly here as stated in the readme.md file.

with raw_orders as (
    select * from {{ ref('raw_orders') }}
),
renamed_and_cast as (
    select
        trim(order_id) as order_id,
        trim(customer_id) as customer_id,
        order_date,
        lower(trim(status)) as status,
        -- There was a null value here that would cause issues
        coalesce(cast(total_amount as decimal(10, 2)), 0.00) as total_amount,
        updated_at,
        loaded_at
    from raw_orders
)
-- Fix: Deduplicate incoming data. This ensures that even if an order has 
-- multiple statuses in the raw file, i'll only pass the latest version.
select * 
from renamed_and_cast
qualify row_number() over (
    partition by order_id 
    order by updated_at desc, loaded_at desc
) = 1