
  
  create view "healthcare"."dev_staging"."stg_patient__patient_logins__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_sessions"
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        device_id,
        ip_address,
        login_at,
        session_token,
        user_agent,
        location_city,
        location_country,
        started_at,
        ended_at,
        duration_seconds,
        page_views,
        is_active,
        created_at
    from source
)

select * from renamed
  );
