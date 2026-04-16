
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_specialties__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_cuisines"
),
renamed as (
    select
        restaurant_cuisine_id,
        restaurant_id        as facility_id,
        cuisine_id,
        is_primary,
        created_at
    from source
)

select * from renamed
  );
