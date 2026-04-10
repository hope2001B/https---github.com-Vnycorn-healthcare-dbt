
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_app_events__dbt_tmp"
  
    as (
      

/*
    App Events Fact Table

    User app interaction events for behavioral analysis.

    Grain: One row per app event
*/

with app_events as (
    select * from "food_delivery"."dev_staging"."stg_analytics__app_events"
    -- will add incremental once we have more data and want to optimize
    
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(event_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as event_sk,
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
    );
  
  