
  
  create view "healthcare"."dev_staging"."stg_patient__patient_preferences__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_preferences"
),
renamed as (
    select
        preference_id,
        customer_id          as patient_id,
        preference_key,
        old_value,
        preference_value,
        event_timestamp,
        preference_category,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
