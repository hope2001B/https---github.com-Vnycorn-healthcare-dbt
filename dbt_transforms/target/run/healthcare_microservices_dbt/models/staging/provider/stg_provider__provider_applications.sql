
  
  create view "healthcare"."dev_staging"."stg_provider__provider_applications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_applications"
),
renamed as (
    select
        application_id,
        applicant_email,
        applicant_phone,
        first_name,
        last_name,
        city,
        state,
        zip_code,
        vehicle_type,
        has_vehicle,
        has_license,
        has_insurance,
        referral_code,
        referral_source,
        application_status,
        submitted_at,
        reviewed_at,
        reviewed_by,
        rejection_reason,
        driver_id            as provider_id,
        created_at
    from source
)

select * from renamed
  );
