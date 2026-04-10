
  
  create view "food_delivery"."dev_intermediate"."int_claims__fraud_signals__dbt_tmp" as (
    

/*
    Fraud Risk Indicators

    Enriches fraud alert records with payment, patient, and encounter context
    to create a comprehensive fraud signal view. Combines automated fraud
    alerts with payment risk scores for holistic fraud detection analysis.

    Grain: One row per fraud alert
    Primary key: alert_id (from fraud_alerts)
*/

with fraud_alerts as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_fraud_alerts"
),

payments as (
    select * from "food_delivery"."dev_staging"."stg_claims__claims"
),

payment_methods as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_submission_methods"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

chargebacks as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_denials"
),

-- Previous fraud alerts per patient
patient_fraud_history as (
    select
        fa.customer_id,
        fa.alert_id,
        count(*) over (
            partition by fa.customer_id
            order by fa.created_at
            rows between unbounded preceding and 1 preceding
        ) as previous_alerts
    from fraud_alerts fa
),

-- Check if payment resulted in chargeback
payment_chargebacks as (
    select
        order_item_id,
        count(*) as chargeback_count,
        sum(billed_amount) as total_chargeback_amount,
        bool_or(is_fraud) as has_confirmed_fraud
    from chargebacks
    group by order_item_id
),

final as (
    select
        -- Alert identifiers
        fa.alert_id,
        


    MD5(
        COALESCE(CAST(fa.alert_id AS VARCHAR), '_NULL_')
    )

 as fraud_signal_key,
        fa.order_item_id,
        fa.customer_id,

        -- Alert details
        fa.alert_type,
        null::numeric as alert_risk_score,
        fnull::varchar as alert_status,
        fa.alert_reason,

        -- Payment context
        p.billed_amount as payment_amount,
        p.currency,
        null::numeric as payment_risk_score,
        p.is_3ds_verified,
        null::varchar as payment_status,
        null::varchar,
        pm.method_type_id as payment_method_type_id,
        pm.card_brand as payment_method_brand,

        -- encounter context
        p.order_id,
        o.total_amount as encounter_total_amount,
        o.restaurant_id,

        -- Combined risk score (alert + payment)
        (coalesce(null::numeric, 0) + coalesce(null::numeric, 0)) / 2.0 as combined_risk_score,

        -- Risk tier
        case
            when (coalesce(null::numeric, 0) + coalesce(null::numeric, 0)) / 2.0 >= 80 then 'critical'
            when (coalesce(null::numeric, 0) + coalesce(null::numeric, 0)) / 2.0 >= 60 then 'high'
            when (coalesce(null::numeric, 0) + coalesce(null::numeric, 0)) / 2.0 >= 40 then 'medium'
            else 'low'
        end as combined_risk_tier,

        -- patient fraud history
        coalesce(cfh.previous_alerts, 0) as patient_previous_fraud_alerts,
        case
            when coalesce(cfh.previous_alerts, 0) = 0 then 'first_alert'
            when cfh.previous_alerts between 1 and 2 then 'repeat_offender'
            else 'serial_offender'
        end as patient_fraud_tier,

        -- Chargeback outcome (if any)
        coalesce(pc.chargeback_count, 0) as resulting_chargebacks,
        coalesce(pc.total_chargeback_amount, 0) as resulting_chargeback_amount,
        coalesce(pc.has_confirmed_fraud, false) as has_confirmed_fraud_chargeback,

        -- Signal validation
        case
            when pc.has_confirmed_fraud then 'true_positive_confirmed'
            when pc.chargeback_count > 0 then 'likely_true_positive'
            when null = 'completed' and pc.chargeback_count is null then 'potential_false_positive'
            else 'unresolved'
        end as signal_accuracy,

        -- Timestamps
        fa.created_at as alert_created_at,
        date(fa.created_at) as alert_date,
        extract(hour from fa.created_at) as alert_hour

    from fraud_alerts fa
    left join payments p on fa.order_item_id = p.order_item_id
    left join payment_methods pm on 1=0
    left join encounters o on p.order_id = o.order_id
    left join patient_fraud_history cfh on fa.alert_id = cfh.alert_id
    left join payment_chargebacks pc on fa.order_item_id = pc.order_item_id
)

select * from final
  );
