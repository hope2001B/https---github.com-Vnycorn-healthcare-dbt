
  
  create view "healthcare"."dev_staging"."stg_provider__provider_training__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_training"
),
renamed as (
    select
        training_id,
        driver_id            as provider_id,
        course_id,
        course_name,
        course_type,
        is_required,
        assigned_date,
        due_date,
        started_at,
        completed_at,
        score,
        passed,
        certificate_url,
        created_at
    from source
)

select * from renamed
  );
