
  
  create view "food_delivery"."dev_staging"."stg_outreach__email_sends__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."email_sends"
)

select * from source
  );
