
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_certifications__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_certifications"
),
renamed as (
    select
        certification_id,
        restaurant_id        as facility_id,
        certification_type,
        certification_name,
        issuing_authority,
        certificate_number,
        issue_date,
        expiry_date,
        status,
        document_url,
        verified,
        verified_by,
        verified_at,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
