
  
  create view "food_delivery"."dev"."dq_currency_valid__dbt_tmp" as (
    

-- Currency codes should be valid ISO 4217 codes
-- Severity: ERROR - invalid currency codes break financial aggregation

select
    'currency_valid' as check_name,
    'ERROR' as severity,
    'appointment' as entity_type,
    cast(order_id as varchar) as entity_id,
    'invalid_enum_value',
    'appointment has invalid or missing currency code: "' || coalesce(currency, 'NULL') || '"'
        || '. Expected a valid ISO 4217 code (e.g. USD, EUR, GBP, CAD)'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_appointments__appointments"
where currency is null
   or length(currency) != 3
   or currency != upper(currency)
   or not regexp_matches(currency, '^[A-Z]{3}$')
  );
