
  
  create view "healthcare"."dev_staging"."stg_outreach__campaign_creatives__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_creatives"
)

select * from source
  );
