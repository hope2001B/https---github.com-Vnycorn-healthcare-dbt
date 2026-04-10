
  
  create view "food_delivery"."dev"."dq_invalid_appointment_quantities__dbt_tmp" as (
    

with encounter_items as (
    select
        order_item_id,
        cpt_code,                                   -- fixed: was procedure_id
        cpt_description,                            -- fixed: was item_name
        units_of_service,
        line_billed_amount,                         -- fixed: was billed_amount
        line_patient_paid,                          -- fixed: was total_price
        created_at
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
),

invalid_quantities as (
    select
        order_item_id,
        cpt_code,
        cpt_description,
        units_of_service,
        line_billed_amount,
        line_patient_paid,
        created_at,
        case
            when units_of_service <= 0 then 'ZERO_OR_NEGATIVE'
            when units_of_service > 50 then 'VERY_HIGH'
            when units_of_service > 20 then 'HIGH'
            else null
        end as issue_type
    from encounter_items
)

select
    'dq_invalid_encounter_item_quantities' as check_name,
    case
        when issue_type = 'ZERO_OR_NEGATIVE' then 'ERROR'
        when issue_type = 'VERY_HIGH' then 'WARNING'
        else 'INFO'
    end as severity,
    order_item_id,
    cpt_code,
    cpt_description,
    units_of_service,
    line_billed_amount,
    line_patient_paid,
    created_at,
    issue_type,
    case
        when issue_type = 'ZERO_OR_NEGATIVE' then 'Invalid units_of_service - remove or correct item'
        when issue_type = 'VERY_HIGH'        then 'Very high units_of_service - verify encounter'
        when issue_type = 'HIGH'             then 'High units_of_service - may be group encounter'
        else 'Review units_of_service'
    end as remediation,
    current_timestamp as checked_at
from invalid_quantities
where issue_type is not null
order by
    case issue_type
        when 'ZERO_OR_NEGATIVE' then 1
        when 'VERY_HIGH' then 2
        else 3
    end
  );
