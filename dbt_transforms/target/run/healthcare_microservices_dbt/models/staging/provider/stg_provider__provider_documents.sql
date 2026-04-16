
  
  create view "healthcare"."dev_staging"."stg_provider__provider_documents__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_documents"
),
renamed as (
    select
        document_id,
        driver_id            as provider_id,
        document_type,
        document_number,
        issuing_authority,
        issue_date,
        expiry_date,
        document_url,
        verification_status,
        verified_at,
        verified_by,
        rejection_reason,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
