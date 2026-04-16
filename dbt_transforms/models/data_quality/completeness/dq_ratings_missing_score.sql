{{
    config(
        materialized='view',
        tags=['data_quality', 'completeness', 'severity_warning']
    )
}}

-- Ratings missing overall_rating score affect quality metrics
-- Severity: WARNING

select
    'ratings_missing_score' as check_name,
    'WARNING' as severity,
    'rating' as entity_type,
    cast(rating_id as varchar) as entity_id,        -- fixed: was tip_id (doesn't exist)
    'missing_required_field' as issue_type,
    'Rating record is missing overall_rating score (appointment_id: '
        || coalesce(cast(appointment_id as varchar), 'N/A') || ')' as issue_details,
    current_timestamp as checked_at

from {{ ref('stg_patient__patient_provider_ratings') }}  -- fixed: was claim_line_items
where overall_rating is null                             -- fixed: was broken cast(null) syntax
