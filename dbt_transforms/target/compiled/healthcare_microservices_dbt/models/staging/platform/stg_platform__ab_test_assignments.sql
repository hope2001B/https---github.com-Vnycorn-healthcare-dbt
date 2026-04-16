

with source as (
    select * from "healthcare"."RAW_PLATFORM"."ab_test_assignments"
)

select * from source