
  
  create view "healthcare"."dev_staging"."stg_grievances__patient_satisfaction__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."customer_satisfaction"
),
renamed as (
    select
        satisfaction_id,
        customer_id          as patient_id,
        overall_score,
        total_surveys,
        avg_rating,
        nps_score,
        last_survey_at,
        created_at
    from source
)

select * from renamed
  );
