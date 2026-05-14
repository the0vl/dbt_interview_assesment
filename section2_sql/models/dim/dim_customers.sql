{{
    config(
        materialized = 'table'
    )
}}

with src_customers as (
    select * from {{ ref('src_customers') }}
)
select 
    customer_id,
    first_name,
    last_name,
    email,
    created_at,
    updated_at
from src_customers
qualify row_number() over (partition by customer_id order by updated_at desc) = 1