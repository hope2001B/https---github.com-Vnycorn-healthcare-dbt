
  
  create view "healthcare"."dev_staging"."stg_provider__providers__dbt_tmp" as (
    
with source as (select * from "healthcare"."RAW_DRIVER"."drivers"),
renamed as (
    select
        driver_id as provider_id, first_name, last_name,
        first_name || ' ' || last_name as full_name,
        email, phone, ssn_last_four,
        null::date as license_expiry_date,
        null::varchar as provider_type,
        null::varchar as specialty,
        null::varchar as sub_specialty,
        null::boolean as board_certified,
        null::varchar as facility_id,
        null::varchar as department,
        null::varchar as employment_type,
        first_delivery_date as hire_date,
        null::boolean as is_active,
        null::boolean as is_accepting_patients,
        'Active'::varchar as status,
        null::numeric as rating_average,
        null::integer as total_encounters,
        null::numeric as total_earnings,
        created_at,
        null::timestamp as updated_at
    from source)
select * from renamed
  );
