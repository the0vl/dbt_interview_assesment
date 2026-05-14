-- I would expect this test to fail since there are some records in the raw_customers table where the created_at timestamp is after the updated_at or loaded_at timestamps, which is not possible.
SELECT 
    customer_id,
    created_at,
    updated_at
from {{ ref('stg_customers') }}
WHERE created_at > updated_at
    or created_at > loaded_at