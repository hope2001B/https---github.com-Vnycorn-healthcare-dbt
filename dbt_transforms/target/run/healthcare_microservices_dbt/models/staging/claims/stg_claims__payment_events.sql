
  
  create view "healthcare"."dev_staging"."stg_claims__payment_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payout_events"
)

select * from source
  );
