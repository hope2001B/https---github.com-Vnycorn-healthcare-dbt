
  
  create view "healthcare"."dev_staging"."stg_provider__provider_preferences__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_preferences"
),
renamed as (
    select
        preference_id,
        driver_id            as provider_id,
        preference_type,
        preference_key,
        preference_value,
        is_active,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
