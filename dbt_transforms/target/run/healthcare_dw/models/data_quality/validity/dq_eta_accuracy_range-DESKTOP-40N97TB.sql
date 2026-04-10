
  
  create view "food_delivery"."dev"."dq_eta_accuracy_range__dbt_tmp" as (
    

-- ETA prediction error (|predicted - actual|) exceeding 120 minutes indicates
-- a broken prediction model or data issue
-- Severity: WARNING - large ETA errors affect patient experience metrics

select
    'eta_accuracy_range' as check_name,
    'WARNING' as severity,
    'eta_prediction' as entity_type,
    cast(prediction_id as varchar) as entity_id,
    'out_of_range',
    'ETA prediction error exceeds 120 minutes. Predicted: '
        || cast(predicted_eta_minutes as varchar) || ' min, Actual: '
        || cast(actual_duration_minutes as varchar) || ' min, Error: '
        || cast(abs(predicted_eta_minutes - actual_duration_minutes) as varchar) || ' min'
        || ' (order_id: ' || coalesce(cast(order_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where predicted_eta_minutes is not null
  and actual_duration_minutes is not null
  and abs(predicted_eta_minutes - actual_duration_minutes) > 120
  );
