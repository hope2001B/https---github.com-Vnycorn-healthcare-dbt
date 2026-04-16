
  
  create view "healthcare"."dev_staging"."stg_outreach__email_opens__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."email_opens"
)

select * from source
  );
