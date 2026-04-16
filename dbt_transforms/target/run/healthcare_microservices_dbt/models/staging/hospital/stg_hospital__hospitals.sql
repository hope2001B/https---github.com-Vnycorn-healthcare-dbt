
  
  create view "healthcare"."dev_staging"."stg_hospital__hospitals__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurants"
),

renamed as (
    select
        restaurant_id   as facility_id,
        restaurant_name as facility_name,

        null::varchar   as facility_type,
        null::varchar as health_permit,
        null::integer as bed_capacity,
        null::date as established_date,
        null::varchar as event_data,
        null::varchar as city,
        null::varchar as state,
        null::varchar as postal_code,
        null::varchar as country,
        null::numeric as latitude,
        null::numeric as longitude,
        null::varchar as phone,
        null::varchar as email,
        null::varchar as website,

        null::boolean as has_emergency,
        null::boolean as has_icu,
        null::boolean as has_surgery,
        null::boolean as has_maternity,
        null::boolean as has_telehealth,

        true::boolean as is_active,
        null::boolean as is_accepting_patients,

        created_at,
        updated_at
    from source
)

select * from renamed
  );
