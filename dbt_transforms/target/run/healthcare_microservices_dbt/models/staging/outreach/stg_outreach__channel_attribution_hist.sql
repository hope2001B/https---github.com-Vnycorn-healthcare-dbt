
  
  create view "healthcare"."dev_staging"."stg_outreach__channel_attribution_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."channel_attribution_hist"
)

select * from source
  );
