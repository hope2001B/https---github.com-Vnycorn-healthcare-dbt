
  
  create view "healthcare"."dev_staging"."stg_outreach__push_sends__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."push_sends"
)

select * from source
  );
