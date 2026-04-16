
  
  create view "healthcare"."dev_staging"."stg_claims__billing_accounts__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."billing_accounts"
),
renamed as (
    select
        billing_account_id,
        account_uuid,
        customer_id          as patient_id,
        restaurant_id        as facility_id,
        driver_id            as provider_id,
        account_type,
        account_status,
        credit_limit,
        current_balance,
        available_credit,
        payment_terms_days,
        auto_pay_enabled,
        default_payment_method_id,
        billing_email,
        billing_address,
        tax_id,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
