
  
  create view "healthcare"."dev_staging"."stg_provider__provider_licenses__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_licenses"
),
renamed as (
    select
        license_id,
        driver_id            as provider_id,
        license_number,
        license_class,
        issuing_state,
        issue_date,
        expiry_date,
        restrictions,
        endorsements,
        document_url,
        verification_status,
        verified_at,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
