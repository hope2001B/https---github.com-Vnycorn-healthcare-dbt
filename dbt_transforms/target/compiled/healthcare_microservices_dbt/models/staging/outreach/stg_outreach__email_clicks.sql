

with source as (
    select * from "healthcare"."RAW_MARKETING"."email_clicks"
),
renamed as (
    select
        click_id,
        send_id,
        customer_id          as patient_id,
        link_url,
        link_name,
        clicked_at
    from source
)

select * from renamed