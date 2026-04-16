
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_documents__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_documents"
),
renamed as (
    select
        document_id,
        restaurant_id        as facility_id,
        document_type,
        document_name,
        file_url,
        file_size_bytes,
        mime_type,
        status,
        uploaded_by,
        reviewed_by,
        reviewed_at,
        expiry_date,
        notes,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
