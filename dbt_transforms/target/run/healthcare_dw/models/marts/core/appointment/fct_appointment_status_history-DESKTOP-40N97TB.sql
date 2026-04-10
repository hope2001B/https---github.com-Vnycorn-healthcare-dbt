
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_appointment_status_history__dbt_tmp"
  
    as (
      

/*
    encounter Status History Fact Table

    Tracks all status transitions throughout the encounter lifecycle.

    Grain: One row per encounter status change event
*/

with encounter_status_history as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointment_status_events"
    -- will add incremental once we have more data and want to optimize
    
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

facilities as (
    select * from "food_delivery"."dev_staging"."stg_hospital__hospitals"
),

-- Get next status for calculating time in each status
status_with_next as (
    select 
        *,
        lead(event_timestamp) over (partition by order_id order by event_timestamp) as next_status_time
    from encounter_status_history
),

final as (
    select
        -- Surrogate key
        md5(cast(coalesce(cast(osh.order_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(osh.created_at as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as encounter_status_history_sk,
        
        -- Natural key
        osh.status_history_id,
        
        -- Foreign keys
        md5(cast(coalesce(cast(osh.order_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as encounter_sk,
        osh.order_id,
        md5(cast(coalesce(cast(o.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_sk,
        o.customer_id,
        md5(cast(coalesce(cast(o.restaurant_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as facility_sk,
        o.restaurant_id,
        md5(cast(coalesce(cast(o.driver_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as provider_sk,
        o.driver_id,
        
        -- Date/time keys
        date(osh.created_at) as status_date,
        extract(hour from osh.created_at) * 60 + extract(minute from osh.created_at) as status_time,
        
        -- Status details
        osh.old_status,
        osh.status as status,
        -- status_sequence_number not available
        
        -- Status transition
        concat(osh.old_status, ' → ', osh.status) as status_transition,
        
        -- encounter context
        o.appointment_type,
        o.appointment_type,
        
        -- facility context
        r.restaurant_name,
        
        -- Timing metrics
        osh.created_at,
        osh.next_status_time,
        datediff('minute', osh.created_at, osh.next_status_time) as minutes_in_status,
        datediff('second', osh.created_at, osh.next_status_time) as seconds_in_status,
        
        -- Time from encounter creation
        datediff('minute', o.created_at, osh.created_at) as minutes_since_encounter_scheduled,
        
        -- Status classification
        case 
            when osh.status in ('pending', 'confirmed') then 'Pre-Preparation'
            when osh.status in ('preparing', 'ready') then 'Preparation'
            when osh.status in ('picked_up', 'in_transit') then 'encounter'
            when osh.status = 'completed' then 'Completed'
            when osh.status in ('cancelled', 'failed') then 'Terminal - Failed'
            else 'Other'
        end as status_phase,
        
        -- Change metadata
        osh.changed_by,
        osh.change_reason,
        
        -- Critical status flags
        case when osh.status = 'confirmed' then true else false end as is_confirmed,
        case when osh.status = 'preparing' then true else false end as is_preparing,
        case when osh.status = 'ready' then true else false end as is_ready,
        case when osh.status = 'picked_up' then true else false end as is_picked_up,
        case when osh.status = 'in_transit' then true else false end as is_in_transit,
        case when osh.status = 'completed' then true else false end as is_completed,
        case when osh.status = 'cancelled' then true else false end as is_cancelled,
        case when osh.status = 'failed' then true else false end as is_failed,
        
        -- Transition type flags
        case 
            when osh.status in ('cancelled', 'failed') 
            then true 
            else false 
        end as is_terminal_failure,
        
        case 
            when osh.old_status = 'pending' and osh.status = 'confirmed' 
            then true 
            else false 
        end as is_initial_confirmation,
        
        case 
            when osh.status = 'completed' 
            then true 
            else false 
        end as is_completion,
        
        -- Performance indicators
        case 
            when osh.status = 'confirmed' 
            and datediff('minute', o.created_at, osh.created_at) <= 2 
            then true 
            else false 
        end as is_fast_confirmation,
        
        case 
            when osh.status = 'ready' 
            and datediff('minute', o.created_at, osh.created_at) <= 30 
            then true 
            else false 
        end as is_fast_preparation,
        
        -- Temporal attributes
        osh.created_at,
        
        -- Metadata
        current_timestamp as dbt_updated_at
        
    from status_with_next osh
    left join encounters o on osh.order_id = o.order_id
    left join patients c on o.customer_id = c.customer_id
    left join facilities r on o.restaurant_id = r.restaurant_id
)

select * from final
    );
  
  