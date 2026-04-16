
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_reviews__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_reviews"
),
renamed as (
    select
        review_id,
        rating_id,
        restaurant_id        as facility_id,
        order_id             as appointment_id,
        customer_id          as patient_id,
        review_title,
        review_text,
        pros,
        cons,
        is_anonymous,
        status,
        moderation_status,
        moderated_by,
        moderated_at,
        helpful_count,
        not_helpful_count,
        report_count,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
