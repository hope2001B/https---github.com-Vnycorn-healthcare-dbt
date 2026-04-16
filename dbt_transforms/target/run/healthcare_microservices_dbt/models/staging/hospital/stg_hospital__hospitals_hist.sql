
  
  create view "healthcare"."dev_staging"."stg_hospital__hospitals_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurants_hist"
),
renamed as (
    select
        hist_id,
        change_type,
        restaurant_id        as facility_id,
        event_data,
        event_timestamp,
        restaurant_name,
        status,
        commission_rate,
        average_rating,
        changed_fields,
        changed_by,
        valid_from,
        valid_to,
        created_at
    from source
)

select * from renamed
  );
