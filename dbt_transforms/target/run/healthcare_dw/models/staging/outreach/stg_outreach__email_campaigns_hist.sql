
  
  create view "food_delivery"."dev_staging"."stg_outreach__email_campaigns_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."email_campaigns_hist"
)

select * from source
  );
