
  
  create view "healthcare"."dev"."dq_restaurants_missing_details__dbt_tmp" as (
    

-- hospitals without name or type cannot be properly listed or categorized
-- Severity: ERROR - essential for marketplace display

select
    'hospitals_missing_details' as check_name,
    'ERROR' as severity,
    'hospital' as entity_type,
    cast(facility_id as varchar) as entity_id,
    'missing_required_field' as issue_type,
    'hospital is missing core details - '
        || case when facility_name is null then 'facility_name ' else '' end
    as issue_details,
    current_timestamp as checked_at

from "healthcare"."dev_staging"."stg_hospital__hospitals"
where facility_name is null
   or 1=0
  );
