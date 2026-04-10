
  
  create view "food_delivery"."dev"."dq_drivers_missing_contact__dbt_tmp" as (
    

-- providers without contact information cannot be reached for dispatching
-- Severity: ERROR - contact info is essential for provider operations

select
    'providers_missing_contact' as check_name,
    'ERROR' as severity,
    'provider' as entity_type,
    cast(driver_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'provider is missing contact information - '
        || case when email is null then 'email ' else '' end
        || case when phone is null then 'phone ' else '' end
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_provider__providers"
where email is null
   or phone is null
  );
