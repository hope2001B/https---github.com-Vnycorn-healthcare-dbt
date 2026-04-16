
  
  create view "healthcare"."dev_staging"."stg_claims__claim_denials_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."chargebacks_hist"
)

select * from source
  );
