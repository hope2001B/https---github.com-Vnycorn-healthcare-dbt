
  
  create view "food_delivery"."dev_staging"."stg_claims__claim_dispute_resolutions__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."dispute_resolutions"
)

select * from source
  );
