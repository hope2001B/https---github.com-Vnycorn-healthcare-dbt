
  
  create view "healthcare"."dev_staging"."stg_outreach__push_notifications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."push_notifications"
)

select * from source
  );
