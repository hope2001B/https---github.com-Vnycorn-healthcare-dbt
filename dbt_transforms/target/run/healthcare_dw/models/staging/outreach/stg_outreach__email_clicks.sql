
  
  create view "food_delivery"."dev_staging"."stg_outreach__email_clicks__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."email_clicks"
)

select * from source
  );
