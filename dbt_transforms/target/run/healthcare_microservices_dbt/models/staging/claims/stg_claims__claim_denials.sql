
  
  create view "healthcare"."dev_staging"."stg_claims__claim_denials__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."chargebacks"
)

select * from source
  );
