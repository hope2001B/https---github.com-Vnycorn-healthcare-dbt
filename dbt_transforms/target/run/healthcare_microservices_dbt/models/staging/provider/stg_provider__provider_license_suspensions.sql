
  
  create view "healthcare"."dev_staging"."stg_provider__provider_license_suspensions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_suspensions"
),
renamed as (
    select
        suspension_id,
        driver_id            as provider_id,
        suspension_type,
        reason,
        description,
        violation_ids,
        start_date,
        end_date,
        is_permanent,
        reinstated,
        reinstated_at,
        reinstated_by,
        reinstatement_conditions,
        created_at
    from source
)

select * from renamed
  );
