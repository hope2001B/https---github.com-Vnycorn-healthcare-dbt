
  
  create view "healthcare"."dev_staging"."stg_outreach__campaign_impressions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_impressions"
)

select * from source
  );
