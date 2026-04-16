
  
  create view "healthcare"."dev_staging"."stg_grievances__patient_satisfaction_surveys__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."csat_surveys"
),
renamed as (
    select
        survey_id,
        ticket_id,
        customer_id          as patient_id,
        rating,
        feedback,
        agent_rating,
        would_recommend,
        sent_at,
        completed_at
    from source
)

select * from renamed
  );
