
  
  create view "food_delivery"."dev_staging"."stg_outreach__health_awareness_campaigns_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_MARKETING"."ad_campaigns_hist"
)

select * from source
  );
