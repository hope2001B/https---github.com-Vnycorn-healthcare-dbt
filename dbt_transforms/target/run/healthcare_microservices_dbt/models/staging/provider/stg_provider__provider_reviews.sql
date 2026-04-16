
  
  create view "healthcare"."dev_staging"."stg_provider__provider_reviews__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_reviews"
),
renamed as (
    select
        review_id,
        driver_id            as provider_id,
        rating_id,
        order_id             as appointment_id,
        customer_id          as patient_id,
        review_text,
        sentiment,
        is_public,
        response_text,
        responded_at,
        flagged,
        flag_reason,
        created_at
    from source
)

select * from renamed
  );
