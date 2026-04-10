
  
  create view "food_delivery"."dev_staging"."stg_claims__invoices__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."invoices"
)

select * from source
  );
