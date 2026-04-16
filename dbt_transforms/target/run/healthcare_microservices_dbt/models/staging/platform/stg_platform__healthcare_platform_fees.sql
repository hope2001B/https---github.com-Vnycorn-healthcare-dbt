
  
  create view "healthcare"."dev_staging"."stg_platform__healthcare_platform_fees__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."platform_fees"
),
renamed as (
    select
        fee_id,
        order_id             as appointment_id,
        fee_type,
        amount,
        percentage,
        base_amount,
        description,
        created_at
    from source
)

select * from renamed
  );
