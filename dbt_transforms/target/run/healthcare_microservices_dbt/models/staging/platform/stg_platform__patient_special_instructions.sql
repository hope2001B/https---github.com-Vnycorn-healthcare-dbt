
  
  create view "healthcare"."dev_staging"."stg_platform__patient_special_instructions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."special_instructions"
),
renamed as (
    select
        instruction_id,
        order_id             as appointment_id,
        order_item_id,
        instruction_type,
        instruction_text,
        created_at
    from source
)

select * from renamed
  );
