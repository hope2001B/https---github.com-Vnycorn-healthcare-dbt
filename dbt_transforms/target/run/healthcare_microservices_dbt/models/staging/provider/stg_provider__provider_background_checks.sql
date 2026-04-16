
  
  create view "healthcare"."dev_staging"."stg_provider__provider_background_checks__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_background_checks"
),
renamed as (
    select
        check_id,
        driver_id            as provider_id,
        check_type,
        provider,
        provider_reference_id,
        status,
        result,
        initiated_at,
        completed_at,
        expiry_date,
        findings,
        created_at
    from source
)

select * from renamed
  );
