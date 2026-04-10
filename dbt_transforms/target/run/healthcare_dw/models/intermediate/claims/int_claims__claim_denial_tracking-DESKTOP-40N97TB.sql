
  
  create view "food_delivery"."dev_intermediate"."int_claims__claim_denial_tracking__dbt_tmp" as (
    

/*
    Chargeback Monitoring

    Tracks chargebacks with full payment and encounter context, monitoring
    chargeback stages, fraud indicators, recovery outcomes, and financial
    impact. Critical for risk management and dispute resolution.

    Grain: One row per chargeback
    Primary key: chargeback_id
*/

with chargebacks as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_denials"
),

payments as (
    select * from "food_delivery"."dev_staging"."stg_claims__claims"
),

payment_methods as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_submission_methods"
),

payment_providers as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_provider_assignments"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

chargeback_reasons as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_denial_reasons"
),

final as (
    select
        -- Chargeback identifiers
        cb.chargeback_id,
        


    MD5(
        COALESCE(CAST(cb.chargeback_id AS VARCHAR), '_NULL_')
    )

 as chargeback_key,
        cb.order_item_id,
        cb.order_id,
        cb.customer_id,

        -- Chargeback details
        cb.amount as chargeback_amount,
        cb.currency,
        cb.status as chargeback_status,
        cb.stage as chargeback_stage,
        cb.is_fraud,
        cb.outcome as chargeback_outcome,
        cb.recovery_amount,

        -- Original payment context
        p.billed_amount as original_payment_amount,
        null::varchar,
        pm.method_type_id as payment_method_type_id,
        pm.card_brand as payment_method_brand,
        null::varchar,
        pp.provider_name,
        null::numeric as original_risk_score,
        p.is_3ds_verified,

        -- Chargeback as percentage of payment
        


    ROUND(
        CASE
            WHEN p.billed_amount IS NULL OR p.billed_amount = 0
            THEN 0
            ELSE (CAST(cb.billed_amount AS DOUBLE) / CAST(p.billed_amount AS DOUBLE)) * 100
        END,
        2
    )

 as chargeback_pct_of_payment,

        -- Recovery analysis
        


    ROUND(
        CASE
            WHEN cb.amount IS NULL OR cb.amount = 0
            THEN 0
            ELSE (CAST(cb.recovery_amount AS DOUBLE) / CAST(cb.amount AS DOUBLE)) * 100
        END,
        2
    )

 as recovery_rate_pct,
        cb.amount - coalesce(cb.recovery_amount, 0) as net_chargeback_loss,

        -- encounter context
        o.total_amount as encounter_total_amount,
        o.restaurant_id,

        -- Time from payment to chargeback
        case
            when cb.received_at is not null and p.completed_at is not null
            then date_diff('day', p.completed_at, cb.received_at)
            else null
        end as days_from_payment_to_chargeback,

        -- Risk classification
        case
            when cb.is_fraud then 'confirmed_fraud'
            when null::numeric >= 60 then 'high_risk_flagged'
            when null::numeric >= 40 then 'medium_risk_flagged'
            else 'low_risk_unflagged'
        end as risk_classification,

        -- Outcome classification
        case
            when cb.outcome = 'won' then 'merchant_won'
            when cb.outcome = 'lost' then 'merchant_lost'
            when cb.outcome is null then 'pending'
            else cb.outcome
        end as outcome_classification,

        -- Timestamps
        cb.received_at,
        p.completed_at as original_payment_completed_at,
        cb.created_at,

        -- Date dimensions
        date(cb.received_at) as chargeback_date

    from chargebacks cb
    left join payments p on cb.order_item_id = p.order_item_id
    left join payment_methods pm on 1=0
    left join payment_providers pp on 1=0
    left join encounters o on cb.order_id = o.order_id
)

select * from final
  );
