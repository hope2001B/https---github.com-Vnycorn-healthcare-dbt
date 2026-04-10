{{
    config(
        materialized='table',
        unique_key='event_sk',
        tags=['marts', 'core', 'facts', 'analytics']
    )
}}

/*
    App Events Fact Table

    User app interaction events for behavioral analysis.

    Grain: One row per app event
*/

with app_events as (
    select * from {{ ref('stg_analytics__app_events') }}
    -- will add incremental once we have more data and want to optimize
    {# {% if is_incremental() %}
    where event_timestamp >= (select max(dbt_updated_at) from {{ this }})
    {% endif %} #}
),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['event_id']) }} as event_sk,
        event_id,
        
        -- Foreign keys
        customer_id,
        session_id,
        event_type_id,
        
        -- Date/Time keys
        date(timestamp) as event_date,
        hour(timestamp) * 60 + minute(timestamp) as event_time,
        
        -- Event details
        event_name,
        platform,
        
        -- Device info
        device_type,
        os_version,
        app_version,
        
        -- Event properties (JSON/text field)
        event_data,
        
        -- Timing
        timestamp as event_timestamp,
        created_at,
        
        -- Metadata
        current_timestamp as dbt_updated_at
        
    from app_events
)

select * from final

