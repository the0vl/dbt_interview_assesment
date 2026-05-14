-- I've set the configuration for this model to incremental because I want to only process new or updated records since the last run, which is more efficient for larger datasets.
-- The on_schema_change set to 'fail' is a safeguard to protect the downstream models from breaking
-- if there are any changes to the source file that we want to include I would alter the on_schema_change:
-- to either append_new_columns
-- or 'sync_all_columns' if columns were deleted.
{{
    config(
        materialized = 'incremental',
        on_schema_change = 'fail'
    )
}}

with src_orders as (
    select * from {{ ref('stg_orders') }}
)

select *
from src_orders
where order_id is not null

{% if is_incremental() %}
    and updated_at > (select max(updated_at) from {{ this }})
{% endif %}