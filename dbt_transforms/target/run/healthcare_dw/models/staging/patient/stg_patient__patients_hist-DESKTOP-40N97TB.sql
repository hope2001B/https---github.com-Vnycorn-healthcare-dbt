
  
  create view "food_delivery"."dev_staging"."stg_patient__patients_hist__dbt_tmp" as (
    
with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customers_hist"
),
renamed as (
    select
        null::varchar           as history_id,
        null::varchar           as customer_id,
        null::varchar           as changed_fields,
        event_data,
        null::varchar           as new_value,
        null::varchar           as change_reason,
        null::varchar           as changed_by,
        first_name,
        last_name,
        null::date              as date_of_birth,
        null::varchar           as gender,
        email,
        phone,
        null::varchar           as null::varchar,
        null::varchar           as secondary_insurance_id,
        null::boolean           as is_active,
        null::timestamp         as valid_from,
        null::timestamp         as valid_to,
        null::timestamp         as created_at
    from source
)
select * from renamed
  );
