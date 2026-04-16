

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."user_journeys"
),
renamed as (
    select
        journey_id,
        customer_id          as patient_id,
        journey_type,
        total_touchpoints,
        first_touchpoint_at,
        last_touchpoint_at,
        converted,
        conversion_value,
        created_at
    from source
)

select * from renamed