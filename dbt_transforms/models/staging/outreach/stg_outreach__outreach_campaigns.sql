{{
    config(
        materialized='view',
        tags=['outreach', 'staging']
    )
}}
with source as (
    select * from {{ source('raw_outreach', 'outreach_campaigns') }}
),
renamed as (
    select
        campaign_id,
        name,
        null::varchar       as objective,
        null::varchar       as status,
        null::varchar       as channel,
        null::varchar       as message_template,
        null::date          as start_date,
        null::date          as end_date,
        null::date          as send_date,
        null::integer       as total_patients_targeted,
        null::integer       as total_sent,
        null::integer       as total_opened,
        null::integer       as total_responded,
        null::integer       as total_appointments_booked,
        null::varchar       as campaign_status,
        null::varchar       as created_by,
        null::timestamp     as created_at,
        null::timestamp     as updated_at
    from source
)
select * from renamed
