-- I will be using ephemeral materialization for this staging model since because I dont want to persist the cleaned data.
-- I also don't want it to be visibile in the database since it's just an intermediate step in the transformation process.
{{
    config(
        materialized = 'ephemeral'
    )
}}
with raw_customers as (
    select * from {{ ref('raw_customers') }}
)
select
    trim(customer_id) as customer_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    lower(trim(email)) as email,
    created_at,
    updated_at,
    loaded_at,
case 
    when created_at > updated_at 
        or created_at > loaded_at 
    then 'FAIL: Impossible Timeline'
    else 'PASS'
    end as test_timestamp_integrity
from raw_customers