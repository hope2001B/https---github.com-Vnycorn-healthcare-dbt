
  
  create view "healthcare"."dev_staging"."stg_claims__refund_initiated_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."refund_initiated_events"
),
renamed as (
    select
        event_id,
        order_id             as appointment_id,
        refund_amount,
        reason,
        initiated_by,
        event_timestamp
    from source
)

select * from renamed
  );
