
  
  create view "food_delivery"."dev"."dq_orphaned_appointment_items__dbt_tmp" as (
    

with encounter_items as (
    select
        order_item_id,
        menu_item_id,
        cpt_code,
        cpt_description,
        units_of_service,
        line_billed_amount,
        line_patient_paid,
        created_at
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
),

customers as (
    select distinct customer_id from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

orphaned_by_customer as (
    select
        oi.order_item_id,
        oi.cpt_code,
        oi.cpt_description,
        oi.units_of_service,
        oi.line_billed_amount,
        oi.line_patient_paid,
        oi.created_at,
        'missing_encounter' as orphan_type
    from encounter_items oi
    left join "food_delivery"."dev_staging"."stg_claims__claim_line_items" cli on oi.order_item_id = cli.order_item_id
    left join customers o on cli.customer_id = o.customer_id
    where o.customer_id is null
)

select
    'dq_orphaned_appointment_items' as check_name,
    'ERROR' as severity,
    order_item_id,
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
