
  
  create view "healthcare"."dev_staging"."stg_outreach__push_notifications_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."push_notifications_hist"
)

select * from source
  );
