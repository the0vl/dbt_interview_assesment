{{
  config(
    materialized = 'table',
    )
}}


with customers as (
    select 
        customer_id,
        first_name,
        last_name,
        email
    from {{ ref('dim_customers') }}
),
orders as (
    select 
        customer_id,
        total_amount
    from {{ ref('fact_orders') }}
)
select
    c.customer_id,
    concat(c.first_name, ' ', c.last_name) as full_name,
    c.email,
    -- I've aggregated revenue and ensured no NULLs in the output
    coalesce(sum(o.total_amount), 0.00) as total_revenue
from customers as c
left join orders as o 
    on c.customer_id = o.customer_id
group by 1, 2, 3
order by total_revenue desc