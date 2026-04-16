
  
  create view "healthcare"."dev_staging"."stg_claims__patient_wallet_balances__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."wallet_balances"
),
renamed as (
    select
        wallet_id,
        wallet_uuid,
        customer_id          as patient_id,
        balance,
        pending_balance,
        reserved_balance,
        currency,
        status,
        last_transaction_at,
        low_balance_threshold,
        auto_reload_enabled,
        auto_reload_amount,
        auto_reload_trigger,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
