
  
  create view "food_delivery"."dev"."dq_freshness_hospitals__dbt_tmp" as (
    

/*
    Data Quality Check: facilities Data Freshness

    Description: Monitors facility data freshness including menu updates
    and availability changes.

    Severity: WARNING
    - facility data changes less frequently than encounters
    - Menu updates should be reflected within hours

    Remediation Steps:
    1. Check facility portal sync
    2. Verify menu management API
    3. Review facility onboarding pipeline
*/

with facility_freshness as (
    select
        max(created_at) as last_facility_added,
        max(updated_at) as last_facility_update,
        count(*) as total_facilities,
        count(case when created_at > current_timestamp - interval '30 days' then 1 end) as new_last_30d
    from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

menu_freshness as (
    select
        max(created_at) as last_procedure_added,
        max(updated_at) as last_menu_update,
        count(case when updated_at > current_timestamp - interval '24 hours' then 1 end) as menu_updates_24h
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
),

freshness_metrics as (
    select
        r.last_facility_added,
        r.last_facility_update,
        r.total_facilities,
        r.new_last_30d,
        m.last_procedure_added,
        m.last_menu_update,
        m.menu_updates_24h,
        extract(epoch from (current_timestamp - r.last_facility_update)) / 3600 as hours_since_facility_update,
        extract(epoch from (current_timestamp - m.last_menu_update)) / 3600 as hours_since_menu_update
    from facility_freshness r
    cross join menu_freshness m
)

select
    'dq_freshness_facilities' as check_name,
    case
        when hours_since_menu_update > 48 then 'WARNING'
        when hours_since_facility_update > 168 then 'WARNING'  -- 1 week
        when menu_updates_24h = 0 then 'INFO'
        else 'OK'
    end as severity,
    last_facility_added,
    last_facility_update,
    total_facilities,
    new_last_30d,
    last_procedure_added,
    last_menu_update,
    menu_updates_24h,
    round(hours_since_facility_update, 2) as hours_since_facility_update,
    round(hours_since_menu_update, 2) as hours_since_menu_update,
    case
        when hours_since_menu_update > 48 then 'No menu updates in 48+ hours - verify facility portal'
        when hours_since_facility_update > 168 then 'No facility updates in 1+ week'
        when menu_updates_24h = 0 then 'No menu changes today - normal for stable menus'
        else 'facility data freshness acceptable'
    end as remediation,
    current_timestamp as checked_at
from freshness_metrics
where hours_since_menu_update > 48
   or hours_since_facility_update > 168
  );
