
  
  create view "healthcare"."dev_staging"."stg_outreach__campaign_creatives_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_creatives_hist"
)

select * from source
  );
