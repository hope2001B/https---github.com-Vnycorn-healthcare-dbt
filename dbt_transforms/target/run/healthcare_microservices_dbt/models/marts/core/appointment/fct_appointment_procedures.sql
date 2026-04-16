
  
    
    

    create  table
      "healthcare"."dev_marts"."fct_appointment_procedures__dbt_tmp"
  
    as (
      

with encounter_items as (
    select * from "healthcare"."dev_staging"."stg_claims__claim_line_items"
),

encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

final as (
    select
        md5(cast(coalesce(cast(oi.claim_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as encounter_item_sk,
        oi.claim_id,
        oi.claim_line_id,
        oi.cpt_code,
        oi.cpt_description,
        oi.service_date,
        oi.service_description,
        oi.place_of_service,
        oi.modifier_code,
        oi.revenue_code,
        oi.restriction_type,
        oi.denial_reason,

        -- Patient / encounter context via patient_id
        o.appointment_id,
        o.patient_id,
        o.patient_id,
        o.facility_id,
        o.provider_id,
        o.status         as encounter_status,
        o.encounter_type,
        o.appointment_at,

        -- Metrics
        oi.units_of_service,
        oi.line_billed_amount,
        oi.line_allowed_amount,
        oi.line_insurance_paid,
        oi.line_patient_paid,
        oi.line_status,

        -- Calculated
        oi.line_billed_amount - coalesce(oi.line_insurance_paid, 0) - coalesce(oi.line_patient_paid, 0) as outstanding_amount,

        -- Metadata
        oi.created_at,
        oi.updated_at,
        current_timestamp as dbt_updated_at

    from encounter_items oi
    left join encounters o
        on oi.patient_id = o.patient_id               -- fixed: no appointment_id in claim_line_items
)

select * from final
    );
  
  