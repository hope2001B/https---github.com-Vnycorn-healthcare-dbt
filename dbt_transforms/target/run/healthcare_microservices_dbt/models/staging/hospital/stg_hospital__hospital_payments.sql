
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_payments__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_payouts"
),
renamed as (
    select
        payout_id,
        restaurant_id        as facility_id,
        payout_period_start,
        payout_period_end,
        gross_amount,
        commission_amount,
        adjustments_amount,
        chargebacks_amount,
        net_amount,
        currency,
        status,
        payment_method,
        bank_account_last_four,
        scheduled_date,
        processed_date,
        transaction_id,
        notes,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
