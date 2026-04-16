
  
  create view "healthcare"."dev_staging"."stg_claims__billing_fee_structures__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."fee_structures"
)

select * from source
  );
