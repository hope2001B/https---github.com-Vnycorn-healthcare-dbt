
  
  create view "healthcare"."dev_staging"."stg_provider__provider_compensation_breakdown__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_adjustments"
),
renamed as (
    select
        adjustment_id,
        driver_id            as provider_id,
        payout_id,
        adjustment_type,
        adjustment_reason,
        description,
        amount,
        approved_by,
        approved_at,
        status,
        created_at
    from source
)

select * from renamed
  );
