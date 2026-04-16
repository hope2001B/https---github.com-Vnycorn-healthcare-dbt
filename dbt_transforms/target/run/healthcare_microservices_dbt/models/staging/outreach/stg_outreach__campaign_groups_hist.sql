
  
  create view "healthcare"."dev_staging"."stg_outreach__campaign_groups_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_groups_hist"
)

select * from source
  );
