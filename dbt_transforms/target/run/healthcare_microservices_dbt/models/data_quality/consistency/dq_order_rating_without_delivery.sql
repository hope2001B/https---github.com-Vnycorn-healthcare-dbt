
  
  create view "healthcare"."dev"."dq_order_rating_without_delivery__dbt_tmp" as (
    

-- Ratings should only exist for appointments that were actually completed
-- Severity: WARNING

select
    'appointment_rating_without_encounter' as check_name,
    'WARNING' as severity,
    'rating' as entity_type,
    cast(t.rating_id as varchar) as entity_id,      -- fixed: using patient_provider_ratings
    'logical_inconsistency' as issue_type,
    'Rating exists for appointment that was not completed (appointment_id: '
        || cast(t.appointment_id as varchar)
        || ', appointment_status: ' || coalesce(o.status, 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "healthcare"."dev_staging"."stg_patient__patient_provider_ratings" t   -- fixed: was claim_line_items
inner join "healthcare"."dev_staging"."stg_appointments__appointments" o
    on t.appointment_id = o.appointment_id                              -- fixed: proper join key
where o.status not in ('completed')
  );
