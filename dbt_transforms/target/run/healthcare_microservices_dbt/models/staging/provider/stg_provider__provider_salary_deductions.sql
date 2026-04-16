
  
  create view "healthcare"."dev_staging"."stg_provider__provider_salary_deductions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_deductions"
),
renamed as (
    select
        deduction_id,
        driver_id            as provider_id,
        payout_id,
        deduction_type,
        deduction_reason,
        description,
        amount,
        order_id             as appointment_id,
        created_at
    from source
)

select * from renamed
  );
