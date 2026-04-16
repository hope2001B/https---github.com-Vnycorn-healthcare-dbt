
  
    
    

    create  table
      "healthcare"."dev_marts"."dim_patient_core__dbt_tmp"
  
    as (
      

with patient_profiles as (
    select * from "healthcare"."dev_intermediate"."int_patients__patient_profile"
),

addresses as (
    select * from "healthcare"."dev_staging"."stg_patient__patient_addresses"
    where is_primary = true
),

insurance as (
    select * from "healthcare"."dev_staging"."stg_patient__patient_insurance_subscriptions"
),

final as (
    select
        p.patient_id,
        p.full_name,
        p.gender,
        p.date_of_birth,
        p.age,
        p.risk_level,
        p.total_conditions,
        p.active_conditions,
        a.event_data as street_address,
        i.insurance_type,
        i.coverage_start_date,
        i.coverage_end_date,
        p.patient_since
    from patient_profiles p
    left join addresses a on p.patient_id = a.patient_id
    left join insurance i on p.patient_id = i.patient_id
)

select * from final
    );
  
  