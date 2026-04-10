
  
  create view "food_delivery"."dev"."dq_risk_score_range__dbt_tmp" as (
    

-- Payment null::numeric should be between 0 and 100
-- Severity: ERROR - out-of-range risk scores break fraud detection

select
    'risk_score_range' as check_name,
    'ERROR' as severity,
    'payment' as entity_type,
    cast(order_item_id as varchar) as entity_id,
    'out_of_range',
    'Payment null::numeric is out of valid range (0-100): ' || cast(null::numeric as varchar)
        || ' (order_id: ' || coalesce(cast(order_id as varchar), 'N/A')
        || ', amount: ' || coalesce(cast(amount as varchar), 'N/A') || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claims"
where null::numeric is not null
  and (null::numeric < 0 or null::numeric > 100)
  );
