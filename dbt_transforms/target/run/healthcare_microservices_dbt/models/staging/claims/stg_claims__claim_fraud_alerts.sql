
  
  create view "healthcare"."dev_staging"."stg_claims__claim_fraud_alerts__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."fraud_alerts"
)

select * from source
  );
