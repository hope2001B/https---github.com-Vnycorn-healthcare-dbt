
  
  create view "healthcare"."dev_staging"."stg_provider__provider_certifications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_certifications"
),
renamed as (
    select
        certification_id,
        driver_id            as provider_id,
        certification_type,
        certification_name,
        issuing_organization,
        issue_date,
        expiry_date,
        certificate_number,
        document_url,
        is_required,
        status,
        created_at
    from source
)

select * from renamed
  );
