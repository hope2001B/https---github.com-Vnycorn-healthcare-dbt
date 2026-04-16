
  
  create view "healthcare"."dev_staging"."stg_outreach__outreach_response_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."promo_applied_events"
)

select * from source
  );
