
  
  create view "food_delivery"."dev_staging"."stg_grievances__grievance_compensation_approvals_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."compensation_approvals_hist"
)

select * from source
  );
