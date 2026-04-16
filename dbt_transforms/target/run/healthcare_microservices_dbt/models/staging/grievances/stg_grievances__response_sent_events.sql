
  
  create view "healthcare"."dev_staging"."stg_grievances__response_sent_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."response_sent_events"
)

select * from source
  );
