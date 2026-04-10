
  
  create view "food_delivery"."dev_intermediate"."int_claims__settlement_tracking__dbt_tmp" as (
    

/*
    Settlement and Reconciliation Tracking

    Tracks payment settlements from initiation through completion, joining
    settlement batch data with individual payment records. Monitors
    settlement timing, discrepancies, and batch processing efficiency.

    Grain: One row per settlement batch
    Primary key: batch_id (from settlement_batches)
*/

with settlement_batches as (
    select * from "food_delivery"."dev_staging"."stg_claims__settlement_batches"
),

payment_settlements as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_settlements"
),

payments as (
    select * from "food_delivery"."dev_staging"."stg_claims__claims"
),

payment_providers as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_provider_assignments"
),

-- Settlement details per batch
batch_details as (
    select
        ps.batch_id,
        count(distinct ps.order_item_id) as payment_count,
        sum(ps.settlement_amount) as total_settled_amount,
        sum(ps.fee_amount) as total_fee_amount,
        sum(ps.billed_amount) as total_net_settled,
        count(case when ps.status = 'settled' then 1 end) as settled_payments,
        count(case when ps.status = 'pending' then 1 end) as pending_payments,
        count(case when ps.status = 'failed' then 1 end) as failed_payments,
        min(ps.settlement_date) as first_settlement_at,
        max(ps.settlement_date) as last_settlement_at
    from payment_settlements ps
    group by ps.batch_id
),

-- Original payment amounts for reconciliation
batch_original_amounts as (
    select
        ps.batch_id,
        sum(p.billed_amount) as total_original_amount,
        sum(p.billed_amount) as total_original_net_amount
    from payment_settlements ps
    inner join payments p on ps.order_item_id = p.order_item_id
    group by ps.batch_id
),

final as (
    select
        -- Batch identifiers
        sb.batch_id,
        


    MD5(
        COALESCE(CAST(sb.batch_id AS VARCHAR), '_NULL_')
    )

 as settlement_key,

        -- Batch details
        null::varchar,
        pp.provider_name,
        sb.status as batch_status,
        sb.gross_amount as batch_declared_amount,
        sb.currency,

        -- Settlement metrics
        coalesce(bd.payment_count, 0) as payment_count,
        round(coalesce(bd.total_settled_amount, 0), 2) as total_settled_amount,
        round(coalesce(bd.total_fee_amount, 0), 2) as total_settlement_fees,
        round(coalesce(bd.total_net_settled, 0), 2) as total_net_settled,

        -- Payment status breakdown
        coalesce(bd.settled_payments, 0) as settled_payments,
        coalesce(bd.pending_payments, 0) as pending_payments,
        coalesce(bd.failed_payments, 0) as failed_payments,

        -- Settlement rate
        


    ROUND(
        CASE
            WHEN bd.payment_count IS NULL OR bd.payment_count = 0
            THEN 0
            ELSE (CAST(bd.settled_payments AS DOUBLE) / CAST(bd.payment_count AS DOUBLE)) * 100
        END,
        2
    )

 as settlement_rate_pct,

        -- Reconciliation
        round(coalesce(boa.total_original_amount, 0), 2) as total_original_payment_amount,
        round(coalesce(bd.total_settled_amount, 0) - coalesce(boa.total_original_amount, 0), 2) as settlement_discrepancy,

        


    ROUND(
        CASE
            WHEN boa.total_original_amount IS NULL OR boa.total_original_amount = 0
            THEN 0
            ELSE (CAST(abs(coalesce(bd.total_settled_amount, 0) - coalesce(boa.total_original_amount, 0)) AS DOUBLE) / CAST(boa.total_original_amount AS DOUBLE)) * 100
        END,
        2
    )

 as discrepancy_pct,

        -- Effective fee rate
        


    ROUND(
        CASE
            WHEN bd.total_settled_amount IS NULL OR bd.total_settled_amount = 0
            THEN 0
            ELSE (CAST(bd.total_fee_amount AS DOUBLE) / CAST(bd.total_settled_amount AS DOUBLE)) * 100
        END,
        2
    )

 as effective_fee_rate_pct,

        -- Processing timeline
        sb.created_at as initiated_at,
        sb.reconciled_at as completed_at,
        bd.first_settlement_at,
        bd.last_settlement_at,

        -- Processing time
        case
            when sb.reconciled_at is not null and sb.created_at is not null
            then date_diff('hour', sb.created_at, sb.reconciled_at)
            else null
        end as batch_processing_hours,

        -- Settlement speed tier
        case
            when sb.reconciled_at is null then 'pending'
            when date_diff('hour', sb.created_at, sb.reconciled_at) <= 24 then 'same_day'
            when date_diff('hour', sb.created_at, sb.reconciled_at) <= 48 then 'next_day'
            when date_diff('hour', sb.created_at, sb.reconciled_at) <= 72 then 'standard'
            else 'delayed'
        end as settlement_speed_tier,

        -- Date dimensions
        date(sb.created_at) as settlement_date,
        sb.created_at

    from settlement_batches sb
    left join payment_providers pp on 1=0
    left join batch_details bd on sb.batch_id = bd.batch_id
    left join batch_original_amounts boa on sb.batch_id = boa.batch_id
)

select * from final
  );
