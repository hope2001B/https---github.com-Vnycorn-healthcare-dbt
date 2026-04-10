
  
  create view "food_delivery"."dev"."dq_eta_missing_predictions__dbt_tmp" as (
    

-- ETA predictions without predicted or actual values cannot be used for accuracy analysis
-- Severity: WARNING - prediction values are needed for model evaluation

select
    'eta_missing_predictions' as check_name,
    'WARNING' as severity,
    'eta_prediction' as entity_type,
    cast(prediction_id as varchar) as entity_id,
    'missing_required_field',
    'ETA prediction is missing values - '
        || case when predicted_eta_minutes is null then 'predicted_eta_minutes ' else '' end
        || case when actual_duration_minutes is null then 'actual_duration_minutes ' else '' end
        || '(order_id: ' || coalesce(cast(order_id as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where predicted_eta_minutes is null
   or actual_duration_minutes is null
  );
