
  
  create view "food_delivery"."dev"."dq_delivery_status_valid__dbt_tmp" as (
    

-- encounter status should be one of the defined valid values
-- Severity: ERROR - invalid status values break dispatch processing

select
    'encounter_status_valid' as check_name,
    'ERROR' as severity,
    'encounter' as entity_type,
    cast(order_id as varchar) as entity_id,
    'invalid_enum_value',
    'encounter has invalid status value: "' || coalesce(status, 'NULL') || '"'
        || '. Expected one of: pending, assigned, picked_up, in_transit, completed, completed, cancelled, failed'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where claim_status is null
   or status not in (
       'pending', 'assigned', 'picked_up', 'in_transit',
       'completed', 'completed', 'cancelled', 'failed'
   )
  );
