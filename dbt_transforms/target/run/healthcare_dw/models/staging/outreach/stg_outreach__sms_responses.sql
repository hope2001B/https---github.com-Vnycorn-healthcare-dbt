
  
  create view "food_delivery"."dev_staging"."stg_outreach__sms_responses__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."sms_responses"
)

select * from source
  );
