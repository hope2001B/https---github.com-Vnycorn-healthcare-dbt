
  
  create view "healthcare"."dev_staging"."stg_outreach__health_awareness_campaigns_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_campaigns_hist"
)

select * from source
  );
