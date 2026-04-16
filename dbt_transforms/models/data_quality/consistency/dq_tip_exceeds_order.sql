{{
    config(
        materialized='view',
        tags=['data_quality', 'consistency', 'severity_warning']
    )
}}

-- Ratings with overall_rating exceeding appointment total are suspicious
-- Severity: WARNING

select
    'tip_exceeds_appointment' as check_name,
    'WARNING' as severity,
    'rating' as entity_type,
    cast(t.rating_id as varchar) as entity_id,       -- fixed: using patient_provider_ratings
    'suspicious_amount' as issue_type,
    'Rating score (' || cast(t.overall_rating as varchar)
        || ') exceeds appointment total_amount (' || cast(o.total_amount as varchar)
        || ') for appointment_id: ' || cast(o.appointment_id as varchar)
    as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_patient__patient_provider_ratings') }} t  -- fixed: was claim_line_items
inner join {{ ref('stg_appointments__appointments') }} o
    on t.appointment_id = o.appointment_id                             -- fixed: proper join key
where o.total_amount is not null
  and t.overall_rating > o.total_amount
