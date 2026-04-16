
  
  create view "healthcare"."dev_staging"."stg_claims__claim_denial_reasons__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."chargeback_reasons"
)

select * from source
  );
