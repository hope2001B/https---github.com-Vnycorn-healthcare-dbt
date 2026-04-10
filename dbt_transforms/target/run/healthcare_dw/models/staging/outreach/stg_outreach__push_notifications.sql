
  
  create view "food_delivery"."dev_staging"."stg_outreach__push_notifications__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."push_notifications"
)

select * from source
  );
