
  
  create view "healthcare"."dev_staging"."stg_provider__provider_salary_payouts__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_payouts"
),
renamed as (
    select
        payout_id,
        driver_id            as provider_id,
        payout_period_start,
        payout_period_end,
        gross_earnings,
        deductions,
        adjustments,
        net_payout,
        payment_method,
        bank_account_last_four,
        status,
        scheduled_date,
        processed_at,
        transaction_id,
        created_at
    from source
)

select * from renamed
  );
