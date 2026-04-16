
  
  create view "healthcare"."dev_staging"."stg_provider__provider_ratings__dbt_tmp" as (
    
with source as (select * from "healthcare"."RAW_DRIVER"."driver_ratings"),
renamed as (
    select
        rating_id, driver_id as provider_id,
        null::varchar as patient_id,
        order_id as appointment_id, overall_rating,
        null::numeric as professionalism_rating,
        timeliness_rating,
        null::numeric as service_rating,
        null::numeric as communication_rating,
        null::numeric as navigation_rating,
        null::text as review_text,
        null::boolean as is_verified,
        null::boolean as is_anonymous,
        null::timestamp as rated_at,
        created_at, null::timestamp as updated_at
    from source)
select * from renamed
  );
