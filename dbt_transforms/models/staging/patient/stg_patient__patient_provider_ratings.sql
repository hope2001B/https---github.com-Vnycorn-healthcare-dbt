{{
  config(
    materialized='view',
    schema='staging'
  )
}}

with source as (
  select * from {{ source('raw_patient', 'customer_ratings_given') }}
),
renamed as (
  select
    rating_id,
    customer_id as patient_id,
    order_id as appointment_id,
    overall_rating,
    food_rating,
    service_rating,
    delivery_rating,
    value_rating,
    would_recommend,
    null::boolean as is_anonymous,
    created_at
  from source
)
select * from renamed
