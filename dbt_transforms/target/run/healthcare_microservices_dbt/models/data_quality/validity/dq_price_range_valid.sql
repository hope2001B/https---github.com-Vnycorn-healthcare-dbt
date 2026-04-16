
  
  create view "healthcare"."dev"."dq_price_range_valid__dbt_tmp" as (
    

-- Claim line item billed amounts should be positive
-- Severity: ERROR

select
    'price_range_valid' as check_name,
    'ERROR' as severity,
    'appointment_item' as entity_type,
    cast(cpt_code as varchar) as entity_id,
    'out_of_range' as issue_type,
    'Item line_billed_amount is non-positive: ' || cast(line_billed_amount as varchar)
        || ' (cpt_code: ' || coalesce(cpt_code, 'N/A')            -- fixed: was item_name
        || ', patient_id: ' || coalesce(cast(patient_id as varchar), 'N/A') || ')'  -- fixed: was appointment_id
    as issue_details,
    current_timestamp as checked_at

from "healthcare"."dev_staging"."stg_claims__claim_line_items"
where line_billed_amount is not null
  and line_billed_amount <= 0
  );
