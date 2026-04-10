
  
  create view "food_delivery"."dev_staging"."stg_claims__claims_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payments_hist"
)

select * from source
  );
