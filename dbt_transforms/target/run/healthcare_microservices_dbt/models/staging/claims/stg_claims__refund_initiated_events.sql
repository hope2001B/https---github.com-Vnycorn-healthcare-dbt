
  
  create view "healthcare"."dev_staging"."stg_claims__refund_initiated_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."refund_initiated_events"
)

select * from source
  );
