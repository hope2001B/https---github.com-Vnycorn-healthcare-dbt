{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_warning']
    )
}}

-- Duplicate items in the same claim (same cpt_code) may indicate double-entry
-- Severity: WARNING

with duplicates as (
    select
        order_item_id,
        cpt_code,                                       -- fixed: was procedure_id (doesn't exist)
        cpt_description,                                -- fixed: was item_name (doesn't exist)
        count(*) as duplicate_count,
        string_agg(cast(order_item_id as varchar), ', ') as appointment_item_ids
    from {{ ref('stg_claims__claim_line_items') }}
    where order_item_id is not null
    group by order_item_id, cpt_code, cpt_description
    having count(*) > 1
)

select
    'duplicate_appointment_items' as check_name,
    'WARNING' as severity,
    'appointment' as entity_type,
    cast(order_item_id as varchar) as entity_id,
    'duplicate_line_items' as issue_type,
    'appointment has ' || cast(duplicate_count as varchar)
        || ' duplicate entries for item "' || coalesce(cpt_description, 'N/A')
        || '" (cpt_code: ' || coalesce(cpt_code, 'N/A')
        || ', appointment_item_ids: ' || appointment_item_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates
