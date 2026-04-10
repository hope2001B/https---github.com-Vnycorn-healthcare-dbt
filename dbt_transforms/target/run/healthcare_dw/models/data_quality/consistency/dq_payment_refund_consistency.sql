
  
  create view "food_delivery"."dev"."dq_payment_refund_consistency__dbt_tmp" as (
    

-- Refunds should only exist for appointments with completed payments
-- A refund on a failed or pending payment is inconsistent
-- Severity: ERROR - refund/payment status inconsistency

select
    'payment_refund_consistency' as check_name,
    'ERROR' as severity,
    'refund' as entity_type,
    cast(r.refund_id as varchar) as entity_id,
    'status_mismatch' as issue_type,
    'Refund (status: ' || coalesce(r.status, 'N/A')
        || ') exists for appointment with payment status: '
        || coalesce(p.claim_status, 'NO_PAYMENT')
        || ' (order_id: ' || cast(r.order_id as varchar) || ')'
    as issue_details,
    current_timestamp as checked_at

from "food_delivery"."dev_staging"."stg_claims__claim_refunds" r
left join "food_delivery"."dev_staging"."stg_claims__claims" p
    on r.order_id = p.order_id
where p.order_item_id is null
   or p.claim_status in ('failed', 'pending', 'cancelled')
  );
