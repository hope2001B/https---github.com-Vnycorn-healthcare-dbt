
  
  create view "food_delivery"."dev_staging"."stg_grievances__response_sent_events__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."response_sent_events"
)

select * from source
  );
