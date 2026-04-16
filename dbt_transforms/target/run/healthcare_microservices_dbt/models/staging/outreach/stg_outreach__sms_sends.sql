
  
  create view "healthcare"."dev_staging"."stg_outreach__sms_sends__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."sms_sends"
)

select * from source
  );
