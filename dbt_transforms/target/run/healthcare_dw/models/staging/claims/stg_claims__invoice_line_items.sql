
  
  create view "food_delivery"."dev_staging"."stg_claims__invoice_line_items__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."invoice_line_items"
)

select * from source
  );
