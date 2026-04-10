
  
  create view "food_delivery"."dev"."dq_order_rating_without_delivery__dbt_tmp" as (
    

-- Tips/ratings should only exist for appointments that were actually completed
-- Severity: WARNING - ratings for non-completed appointments are suspicious

select
    'appointment_rating_without_encounter' as check_name,
    'WARNING' as severity,
    'tip' as entity_type,
    cast(t.tip_id as varchar) as entity_id,
    'logical_inconsistency',
    'Tip/rating exists for appointment that was not completed (order_id: '
        || cast(t.order_id as varchar)
        || ', appointment_status: ' || coalesce(o.status, 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claim_line_items" t
inner join "food_delivery"."dev_staging"."stg_appointments__appointments" o
    on t.order_id = o.order_id
where o.status not in ('completed', 'completed')
  );
