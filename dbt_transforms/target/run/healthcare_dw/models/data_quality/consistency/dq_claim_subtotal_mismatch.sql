
  
  create view "food_delivery"."dev"."dq_claim_subtotal_mismatch__dbt_tmp" as (
    

with claims as (
    select
        order_item_id,
        adjustment_amount,
        billed_amount
    from "food_delivery"."dev_staging"."stg_claims__claims"
),

claim_procedure_totals as (
    select
        menu_item_id,                                   -- fixed: shared key between claim_line_items and claims
        sum(line_billed_amount) as calculated_subtotal,
        count(*) as procedure_count
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
    group by menu_item_id
),

subtotal_comparison as (
    select
        c.order_item_id,
        c.adjustment_amount as recorded_subtotal,
        cpt.calculated_subtotal,
        cpt.procedure_count,
        c.adjustment_amount - cpt.calculated_subtotal as difference,
        case
            when cpt.calculated_subtotal > 0 then
                abs(c.adjustment_amount - cpt.calculated_subtotal) / cpt.calculated_subtotal * 100
            else 0
        end as pct_difference
    from claims c
    inner join claim_procedure_totals cpt
        on c.order_item_id = cpt.menu_item_id           -- join via shared item reference
    where abs(c.adjustment_amount - cpt.calculated_subtotal) > 0.01
)

select
    'dq_claim_subtotal_mismatch' as check_name,
    case
        when abs(difference) > 10 then 'ERROR'
        when pct_difference > 5   then 'WARNING'
        else 'INFO'
    end as severity,
    order_item_id,
    recorded_subtotal,
    calculated_subtotal,
    procedure_count,
    round(difference, 2) as difference,
    round(pct_difference, 2) as pct_difference,
    case
        when difference > 0 then 'adjustment_amount higher than procedures'
        else 'adjustment_amount lower than procedures'
    end as remediation,
    current_timestamp as checked_at
from subtotal_comparison
order by abs(difference) desc
  );
