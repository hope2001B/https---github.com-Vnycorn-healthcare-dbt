
  
  create view "food_delivery"."dev"."dq_duplicate_drivers__dbt_tmp" as (
    

-- Duplicate provider records by email indicate onboarding issues
-- Severity: ERROR - duplicate providers cause earnings and dispatch conflicts

with duplicates as (
    select
        lower(email) as email_lower,
        count(*) as duplicate_count,
        string_agg(cast(driver_id as varchar), ', ') as provider_ids
    from "food_delivery"."dev_staging"."stg_provider__providers"
    where email is not null
    group by lower(email)
    having count(*) > 1
)

select
    'duplicate_providers' as check_name,
    'ERROR' as severity,
    'provider' as entity_type,
    provider_ids as entity_id,
    'duplicate_natural_key' as issue_type,
    'Email "' || email_lower || '" is shared by ' || cast(duplicate_count as varchar)
        || ' provider records (IDs: ' || provider_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates
  );
