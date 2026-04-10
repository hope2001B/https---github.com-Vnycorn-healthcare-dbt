
  
  create view "food_delivery"."dev_staging"."stg_outreach__outreach_response_events__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."promo_applied_events"
)

select * from source
  );
