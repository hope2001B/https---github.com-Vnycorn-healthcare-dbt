{{
    config(
        materialized='table',
        unique_key='session_sk',
        tags=['marts', 'core', 'facts', 'analytics']
    )
}}

/*
    Sessions Fact Table

    User session analytics for engagement tracking.

    Grain: One row per user session
*/

with sessions as (
    select * from {{ ref('stg_analytics__session_data') }}
    -- will add incremental once we have more data and want to optimize
     {# {% if is_incremental() %}
    where session_end_at >= (select max(dbt_updated_at) from {{ this }})
    {% endif %} #}
),

encounters as (
    select * from {{ ref('stg_appointments__appointments') }}
),

session_encounters as (
    select
        s.session_id,
        count(*) as encounter_count,
        sum(o.total_amount) as session_revenue
    from sessions s
    left join encounters o on s.appointment_id = o.appointment_id
    where s.session_id is not null
    group by s.session_id
),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['s.session_id']) }} as session_sk,
        s.session_id,
        
        -- Foreign keys
        {{ dbt_utils.generate_surrogate_key(['s.patient_id']) }} as patient_sk,
        s.patient_id,
        {{ dbt_utils.generate_surrogate_key(['s.patient_id']) }} as device_sk,
        s.patient_id,
        
        -- Date/Time keys
        date(s.start_time) as session_date,
        hour(s.start_time) * 60 + minute(s.start_time) as session_time,
        
        -- Session details
        -- session_number not available
        -- session_source not available
        null as session_medium,
        null as session_campaign,
        
        -- Device info
        s.device_type,
        
        -- Timing
        s.start_time,
        s.end_time,
        
        -- Engagement metrics
        s.page_views,
        
        -- Conversion
        so.encounter_count,
        so.session_revenue,
        case when so.encounter_count > 0 then true else false end as is_converted,
        
        -- Metadata
        current_timestamp as dbt_updated_at
        
    from sessions s
    left join session_encounters so on s.session_id = so.session_id
)

select * from final

