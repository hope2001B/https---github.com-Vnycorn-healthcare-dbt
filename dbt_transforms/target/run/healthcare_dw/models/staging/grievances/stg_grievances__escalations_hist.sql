
  
  create view "food_delivery"."dev_staging"."stg_grievances__escalations_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."escalations_hist"
)

select * from source
  );
