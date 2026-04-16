
  
  create view "healthcare"."dev_staging"."stg_analytics__healthcare_events__dbt_tmp" as (
    -- stg_analytics__healthcare_events.sql


with source as (
    select * from "healthcare"."RAW_ANALYTICS"."app_events"
),

renamed as (
    select
        -- Primary key
        event_id,

        -- Foreign keys
        customer_id as patient_id,
        null::varchar as facility_id,     -- not present in source; retained for downstream compat

        -- Event details
        event_name,                         -- login, appointment_booked, claim_submitted
        platform        as event_source,    -- mobile_app, web, patient_portal (was: event_source)
        timestamp       as event_timestamp, -- renamed from: timestamp
        session_id,

        -- Device info
        device_type,                        -- mobile, desktop, tablet
        os_version      as operating_system, -- renamed from: os_version
        null::varchar   as browser,         -- not present in source

        -- App info
        app_version,

        -- Timestamps
        created_at

    from source
)

select * from renamed
  );
