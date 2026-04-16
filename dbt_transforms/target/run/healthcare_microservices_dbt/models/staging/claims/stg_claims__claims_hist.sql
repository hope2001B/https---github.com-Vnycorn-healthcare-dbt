
  
  create view "healthcare"."dev_staging"."stg_claims__claims_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payments_hist"
)

select * from source
  );
