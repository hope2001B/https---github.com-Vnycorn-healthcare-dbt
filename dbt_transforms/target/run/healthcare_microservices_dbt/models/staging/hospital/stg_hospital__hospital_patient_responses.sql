
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_patient_responses__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_responses"
),
renamed as (
    select
        response_id,
        review_id,
        restaurant_id        as facility_id,
        responder_id,
        response_text,
        status,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
