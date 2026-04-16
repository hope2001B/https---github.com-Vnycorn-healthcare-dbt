
  
  create view "healthcare"."dev_staging"."stg_claims__claims_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."payments_hist"
),
renamed as (
    select
        hist_id,
        payment_type,
        payment_id,
        event_data,
        event_timestamp,
        payment_uuid,
        order_id             as appointment_id,
        customer_id          as patient_id,
        amount,
        status,
        change_type,
        changed_fields,
        changed_by,
        valid_from,
        valid_to,
        created_at
    from source
)

select * from renamed
  );
