
  
  create view "healthcare"."dev_staging"."stg_provider__provider_incidents__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_incidents"
),
renamed as (
    select
        incident_id,
        driver_id            as provider_id,
        order_id             as appointment_id,
        incident_type,
        incident_date,
        incident_time,
        location_lat,
        location_lng,
        location_address,
        description,
        severity,
        injuries_reported,
        property_damage,
        police_report_number,
        insurance_claim_id,
        witnesses,
        status,
        resolution,
        resolved_at,
        created_at
    from source
)

select * from renamed
  );
