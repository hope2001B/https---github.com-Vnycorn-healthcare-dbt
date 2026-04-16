
  
  create view "healthcare"."dev_staging"."stg_provider__provider_salary_payouts__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_payouts"
)

select * from source
  );
