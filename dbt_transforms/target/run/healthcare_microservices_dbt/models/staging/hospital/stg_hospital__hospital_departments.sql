
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_departments__dbt_tmp" as (
    
with source as (
    select * from "healthcare"."RAW_RESTAURANT"."menu_categories"
),
renamed as (
    select
        category_id,
        restaurant_id as facility_id,
        category_name,
        null::varchar       as description,
        null::integer       as sort_order,
        null::integer       as room_count,
        null::integer       as bed_count,
        null::integer       as staff_count,
        null::time          as operating_hours_start,
        null::time          as operating_hours_end,
        null::boolean       as is_24_hours,
        null::integer       as max_daily_appointments,
        is_active,
        created_at,
        null::timestamp     as updated_at
    from source
)
select * from renamed
  );
