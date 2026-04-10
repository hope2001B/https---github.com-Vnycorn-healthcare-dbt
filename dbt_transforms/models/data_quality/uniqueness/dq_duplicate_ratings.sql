{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_warning']
    )
}}

-- Duplicate ratings for the same patient and order
-- Severity: WARNING - duplicate ratings skew quality metrics

with duplicates as (
    select
        customer_id,
        order_item_id,
        count(*) as duplicate_count,
        string_agg(cast(order_item_id as varchar), ', ') as item_ids
    from {{ ref('stg_claims__claim_line_items') }}
    where customer_id is not null
      and order_item_id is not null
    group by customer_id, order_item_id              -- fixed: was GROUP BY appointment_id (doesn't exist)
    having count(*) > 1
)

select
    'duplicate_ratings' as check_name,
    'WARNING' as severity,
    'claim_line_item' as entity_type,
    item_ids as entity_id,
    'duplicate_composite_key' as issue_type,
    'patient ' || cast(customer_id as varchar) || ' has '
        || cast(duplicate_count as varchar) || ' duplicate line items for '
        || cast(order_item_id as varchar) || ' (item_ids: ' || item_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates
