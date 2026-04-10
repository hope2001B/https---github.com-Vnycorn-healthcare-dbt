
  
  create view "food_delivery"."dev_staging"."stg_claims__claim_denials_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."chargebacks_hist"
)

select * from source
  );
