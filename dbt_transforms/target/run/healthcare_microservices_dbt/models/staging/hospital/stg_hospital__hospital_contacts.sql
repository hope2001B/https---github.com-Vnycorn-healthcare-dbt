
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_contacts__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_contacts"
),
renamed as (
    select
        contact_id,
        restaurant_id        as facility_id,
        contact_type,
        first_name,
        last_name,
        title,
        email,
        phone,
        is_primary,
        receives_orders,
        receives_reports,
        receives_payments,
        preferred_contact_method,
        notes,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
