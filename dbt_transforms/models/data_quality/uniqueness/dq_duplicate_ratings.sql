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
        patient_id,
        claim_id,
        count(*) as duplicate_count,
        string_agg(cast(cpt_code as varchar), ', ') as item_ids
    from {{ ref('stg_claims__claim_line_items') }}
    where patient_id is not null
      and claim_id is not null
    group by patient_id, claim_id              -- fixed: was GROUP BY appointment_id (doesn't exist)
    having count(*) > 1
)

select
    'duplicate_ratings' as check_name,
    'WARNING' as severity,
    'claim_line_item' as entity_type,
    item_ids as entity_id,
    'duplicate_composite_key' as issue_type,
    'patient ' || cast(patient_id as varchar) || ' has '
        || cast(duplicate_count as varchar) || ' duplicate line items (cpt_codes: ' || item_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates
