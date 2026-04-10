
  
  create view "food_delivery"."dev_staging"."stg_claims__claims__dbt_tmp" as (
    
with source as (
    select * from "food_delivery"."RAW_PAYMENTS"."payments"
),
renamed as (
    select
        order_id            as order_item_id,
        customer_id,
        provider_id         as restaurant_id,
        order_id,
        null::varchar       as plan_id,
        null::varchar       as claim_type,
        null::varchar       as claim_status,
        null::date          as service_date,
        null::date          as submission_date,
        null::numeric       as billed_amount,
        null::numeric       as allowed_amount,
        null::numeric       as insurance_paid_amount,
        null::numeric       as patient_paid_amount,
        null::numeric       as adjustment_amount,
        null::numeric       as outstanding_amount,
        null::varchar       as denial_reason,
        null::varchar       as denial_code,
        null::varchar       as appeal_status,
        null::date          as appeal_date,
        null::date          as adjudication_date,
        null::integer       as days_to_adjudication,
        null::date          as payment_date,
        null::integer       as days_to_payment,
        null::timestamp     as created_at,
        null::timestamp     as updated_at
    from source
)
select * from renamed
  );
