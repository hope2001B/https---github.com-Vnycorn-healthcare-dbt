
  
  create view "healthcare"."dev_staging"."stg_provider__provider_incentives__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_incentives"
),
renamed as (
    select
        driver_incentive_id,
        driver_id            as provider_id,
        incentive_program_id,
        enrolled_at,
        status,
        progress_value,
        target_value,
        progress_percentage,
        earned_amount,
        paid_amount,
        expires_at,
        completed_at,
        created_at
    from source
)

select * from renamed
  );
