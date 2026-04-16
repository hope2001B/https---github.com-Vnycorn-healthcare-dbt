{{
  config(
    materialized='view',
    schema='staging'
  )
}}

with source as (
  select * from {{ source('raw_patient', 'customer_reviews_written') }}
),
renamed as (
  select
    review_id,
    customer_id as patient_id,
    order_id as appointment_id,
    cast(null as varchar) as review_text,
    created_at
  from source
)
select * from renamed
