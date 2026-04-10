
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_patient_portal_sessions_events__dbt_tmp"
  
    as (
      

/*
    Sessions Fact Table

    User session analytics for engagement tracking.

    Grain: One row per user session
*/

with sessions as (
    select * from "food_delivery"."dev_staging"."stg_analytics__session_data"
    -- will add incremental once we have more data and want to optimize
     
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

session_encounters as (
    select
        s.session_id,
        count(*) as encounter_count,
        sum(o.total_amount) as session_revenue
    from sessions s
    left join encounters o on s.order_id = o.appointment_id
    where s.session_id is not null
    group by s.session_id
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(s.session_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as session_sk,
        s.session_id,
        
        -- Foreign keys
        md5(cast(coalesce(cast(s.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_sk,
        s.customer_id,
        md5(cast(coalesce(cast(s.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as device_sk,
        s.customer_id,
        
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
    );
  
  