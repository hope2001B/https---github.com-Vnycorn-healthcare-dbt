
  
  create view "healthcare"."dev_staging"."stg_patient__patient_care_wishlist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_wishlist"
),
renamed as (
    select
        wishlist_id,
        customer_id          as patient_id,
        item_type,
        item_id,
        item_name,
        restaurant_id        as facility_id,
        restaurant_name,
        notes,
        notification_enabled,
        created_at
    from source
)

select * from renamed
  );
