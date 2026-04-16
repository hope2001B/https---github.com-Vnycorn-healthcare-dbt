
  
  create view "healthcare"."dev_staging"."stg_claims__claim_provider_assignments__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payment_providers"
)

select * from source
  );
