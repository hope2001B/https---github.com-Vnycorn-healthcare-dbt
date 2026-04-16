
  
  create view "healthcare"."dev_intermediate"."int_patients__patient_profile__dbt_tmp" as (
    

with patients as (
    select * from "healthcare"."dev_staging"."stg_patient__patients"
),

medical_conditions as (
    select
        patient_id,
        count(distinct restriction_name) as condition_count,
        count(distinct case when is_active then restriction_name end) as active_condition_count
    from "healthcare"."dev_staging"."stg_patient__patient_medical_conditions"
    group by 1
),

patient_profiles as (
    select
        p.patient_id,
        p.full_name,
        p.gender,
        p.date_of_birth,
        -- Calculate age in years
        date_diff('year', p.date_of_birth, current_date) as age,
        coalesce(mc.condition_count, 0) as total_conditions,
        coalesce(mc.active_condition_count, 0) as active_conditions,
        -- Simple risk level logic
        case
            when mc.active_condition_count >= 3 then 'High'
            when mc.active_condition_count >= 1 then 'Medium'
            else 'Low'
        end as risk_level,
        p.created_at as patient_since
    from patients p
    left join medical_conditions mc on p.patient_id = mc.patient_id
)

select * from patient_profiles
  );
