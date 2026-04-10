
  
  create view "food_delivery"."dev"."dq_claim_subtotal_mismatch__dbt_tmp" as (
    
with claims as (
    select
        order_item_id,
        null::numeric,
        total_amount
    from "food_delivery"."dev_staging"."stg_claims__claims"
),
claim_procedure_totals as (
    select
        order_item_id,
        sum(line_billed_amount) as calculated_subtotal,
        count(*) as procedure_count
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
    group by order_item_id
),
subtotal_comparison as (
    select
        c.order_item_id,
        null::numeric as recorded_subtotal,
        cpt.calculated_subtotal,
        cpt.procedure_count,
        null::numeric - cpt.calculated_subtotal as difference,
        case
            when cpt.calculated_subtotal > 0 then
                abs(null::numeric - cpt.calculated_subtotal) / cpt.calculated_subtotal * 100
            else 0
        end as pct_difference
    from claims c
    inner join claim_procedure_totals cpt on c.order_item_id = cpt.order_item_id
    where abs(null::numeric - cpt.calculated_subtotal) > 0.01
)
select
    'dq_claim_subtotal_mismatch' as check_name,
    case
        when abs(difference) > 10 then 'ERROR'
        when pct_difference > 5 then 'WARNING'
        else 'INFO'
    end as severity,
    order_item_id,
    recorded_subtotal,
    calculated_subtotal,
    procedure_count,
    round(difference, 2) as difference,
    round(pct_difference, 2) as pct_difference,
    case
        when difference > 0 then 'null::numeric higher than procedures'
        else 'null::numeric lower than procedures'
    end as remediation,
    current_timestamp as checked_at
from subtotal_comparison
order by abs(difference) desc
  );
