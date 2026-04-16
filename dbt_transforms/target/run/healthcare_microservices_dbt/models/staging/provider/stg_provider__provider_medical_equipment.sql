
  
  create view "healthcare"."dev_staging"."stg_provider__provider_medical_equipment__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_equipment"
),
renamed as (
    select
        equipment_id,
        driver_id            as provider_id,
        equipment_type,
        equipment_name,
        serial_number,
        issued_date,
        return_date,
        condition_at_issue,
        condition_at_return,
        deposit_amount,
        deposit_returned,
        status,
        created_at
    from source
)

select * from renamed
  );
