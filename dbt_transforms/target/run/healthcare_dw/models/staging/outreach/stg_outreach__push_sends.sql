
  
  create view "food_delivery"."dev_staging"."stg_outreach__push_sends__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."push_sends"
)

select * from source
  );
