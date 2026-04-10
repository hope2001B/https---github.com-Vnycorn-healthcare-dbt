
  
  create view "food_delivery"."dev_staging"."stg_patient__patients__dbt_tmp" as (
    
with source as (select * from "food_delivery"."RAW_CUSTOMER"."customers"),
renamed as (
    select
        customer_id as patient_id, customer_id,
        first_name, last_name,
        first_name || ' ' || last_name as full_name,
        email, phone,
        null::date as date_of_birth, null::integer as age,
        null::varchar as gender, null::varchar as blood_type,
        null::varchar as primary_language, null::varchar as account_status,
        null::boolean as is_active, null::varchar as insurance_status,
        null::varchar as primary_provider_id, null::varchar as referred_by_patient_id,
        null::varchar as event_data, null::varchar as city,
        null::varchar as state, null::varchar as postal_code,
        null::varchar as country, null::varchar as emergency_contact_name,
        null::varchar as emergency_contact_phone,
        updated_at, updated_at as created_at
    from source)
select * from renamed
  );
