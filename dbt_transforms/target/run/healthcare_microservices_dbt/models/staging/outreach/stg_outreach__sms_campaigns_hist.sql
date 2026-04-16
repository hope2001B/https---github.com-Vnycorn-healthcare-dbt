
  
  create view "healthcare"."dev_staging"."stg_outreach__sms_campaigns_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."sms_campaigns_hist"
)

select * from source
  );
