
  
  create view "healthcare"."dev_staging"."stg_outreach__outreach_channels__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."marketing_channels"
)

select * from source
  );
