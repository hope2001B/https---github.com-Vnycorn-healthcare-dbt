
  
  create view "healthcare"."dev"."dq_orphaned_appointment_items__dbt_tmp" as (
    

with encounter_items as (
    select
        claim_id,
        claim_line_id,
        cpt_code,
        cpt_description,
        units_of_service,
        line_billed_amount,
        line_patient_paid,
        created_at
    from "healthcare"."dev_staging"."stg_claims__claim_line_items"
),

customers as (
    select distinct patient_id from "healthcare"."dev_staging"."stg_appointments__appointments"
),

orphaned_by_customer as (
    select
        oi.claim_id,
        oi.cpt_code,
        oi.cpt_description,
        oi.units_of_service,
        oi.line_billed_amount,
        oi.line_patient_paid,
        oi.created_at,
        'missing_encounter' as orphan_type
    from encounter_items oi
    left join "healthcare"."dev_staging"."stg_claims__claim_line_items" cli on oi.claim_id = cli.claim_id
    left join customers o on cli.patient_id = o.patient_id
    where o.patient_id is null
)

select
    'dq_orphaned_appointment_items' as check_name,
    'ERROR' as severity,
    claim_id,
    cpt_code,
    cpt_description,
    units_of_service,
    line_billed_amount,
    line_patient_paid,
    created_at,
    orphan_type,
    'Patient not found in appointments - archive item or reconcile encounter' as remediation,
    current_timestamp as checked_at
from orphaned_by_customer
order by created_at desc
  );
