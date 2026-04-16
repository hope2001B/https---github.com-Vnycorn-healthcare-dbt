
  
  create view "healthcare"."dev_staging"."stg_claims__claim_fraud_rules__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."fraud_rules"
)

select * from source
  );
