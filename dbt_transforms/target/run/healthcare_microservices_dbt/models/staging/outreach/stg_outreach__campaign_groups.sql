
  
  create view "healthcare"."dev_staging"."stg_outreach__campaign_groups__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_groups"
)

select * from source
  );
