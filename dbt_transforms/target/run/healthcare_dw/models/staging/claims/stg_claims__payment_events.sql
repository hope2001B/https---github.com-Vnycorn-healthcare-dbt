
  
  create view "food_delivery"."dev_staging"."stg_claims__payment_events__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payout_events"
)

select * from source
  );
