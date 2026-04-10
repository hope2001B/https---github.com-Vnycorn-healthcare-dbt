
  
  create view "food_delivery"."dev"."dq_duplicate_eta_predictions__dbt_tmp" as (
    

-- Multiple ETA predictions per appointment may be legitimate (updated predictions)
-- but exact duplicates (same prediction values) indicate processing errors
-- Severity: WARNING - duplicate predictions may affect accuracy metrics

with duplicates as (
    select
        order_id,
        predicted_eta_minutes,
        count(*) as duplicate_count,
        string_agg(cast(prediction_id as varchar), ', ') as prediction_ids
    from "food_delivery"."dev_staging"."stg_appointments__appointments"
    where order_id is not null
    group by order_id, predicted_eta_minutes
    having count(*) > 1
)

select
    'duplicate_eta_predictions' as check_name,
    'WARNING' as severity,
    'eta_prediction' as entity_type,
    cast(order_id as varchar) as entity_id,
    'duplicate_per_appointment',
    'appointment has ' || cast(duplicate_count as varchar)
        || ' identical ETA predictions of ' || coalesce(cast(predicted_eta_minutes as varchar), 'N/A')
        || ' minutes (prediction_ids: ' || prediction_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates
  );
