
  
  create view "food_delivery"."dev"."dq_tips_missing_amount__dbt_tmp" as (
    

-- Claim line items without patient paid amount cannot be reconciled
-- Severity: ERROR

select
    'tips_missing_amount' as check_name,
    'ERROR' as severity,
    'claim_line_item' as entity_type,
    cast(order_item_id as varchar) as entity_id,     -- fixed: was tip_id (doesn't exist)
    'missing_required_field' as issue_type,
    'Claim line item is missing line_patient_paid (customer_id: '
        || coalesce(cast(customer_id as varchar), 'N/A') || ')' as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
where line_patient_paid is null                      -- fixed: was cast(null) with no column reference
  );
