

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."ab_test_assignments"
)

select * from source