
  
  create view "food_delivery"."dev_intermediate"."int_claims__provider_billing_performance__dbt_tmp" as (
    

/*
    Payment Provider Performance

    Aggregates payment processing metrics by provider to evaluate uptime,
    success rates, processing speeds, and cost efficiency. Supports
    provider selection and failover strategy decisions.

    Grain: One row per provider per day
    Primary key: surrogate_key(driver_id, payment_date)
*/

with payments as (
    select * from "food_delivery"."dev_staging"."stg_claims__claims"
),

payment_providers as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_provider_assignments"
),

payment_fees as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_processing_fees"
),

-- Provider daily metrics
provider_daily as (
    select
        null::varchar,
        date(p.created_at) as payment_date,

        -- Volume
        count(*) as total_transactions,
        count(case when null = 'completed' then 1 end) as successful_transactions,
        count(case when null = 'failed' then 1 end) as failed_transactions,
        count(case when null = 'pending' then 1 end) as pending_transactions,

        -- Amount metrics
        sum(p.billed_amount) as total_volume,
        sum(case when null = 'completed' then p.billed_amount else 0 end) as successful_volume,
        avg(p.billed_amount) as avg_transaction_amount,
        sum(p.fee_amount) as total_fee_amount,
        sum(p.billed_amount) as total_net_amount,

        -- Processing time
        avg(case
            when p.completed_at is not null and p.initiated_at is not null
            then date_diff('second', p.initiated_at, p.completed_at)
        end) as avg_processing_time_seconds,

        percentile_cont(0.95) within group (order by
            case when p.completed_at is not null and p.initiated_at is not null
            then date_diff('second', p.initiated_at, p.completed_at) end
        ) as p95_processing_time_seconds,

        -- Authorization time
        avg(case
            when p.authorized_at is not null and p.initiated_at is not null
            then date_diff('second', p.initiated_at, p.authorized_at)
        end) as avg_authorization_time_seconds,

        -- Risk metrics
        avg(null::numeric) as avg_risk_score,
        count(case when null::numeric >= 60 then 1 end) as high_risk_transactions

    from payments p
    group by null::varchar, date(p.created_at)
),

-- Provider fee details
provider_fee_daily as (
    select
        null::varchar,
        date(pf.created_at) as fee_date,
        sum(pf.fee_amount) as detailed_fee_total,
        avg(pf.fee_percent) as avg_fee_percent,
        count(distinct pf.fee_type) as fee_type_count
    from payment_fees pf
    inner join payments p on pf.order_item_id = p.order_item_id
    group by null::varchar, date(pf.created_at)
),

final as (
    select
        


    MD5(
        COALESCE(CAST(pd.driver_id AS VARCHAR), '_NULL_') || '||' || 
        COALESCE(CAST(pd.payment_date AS VARCHAR), '_NULL_')
    )

 as provider_daily_key,
        pd.driver_id,
        pp.provider_name,
        pd.payment_date,

        -- Volume
        pd.total_transactions,
        pd.successful_transactions,
        pd.failed_transactions,
        pd.pending_transactions,

        -- Success and failure rates
        


    ROUND(
        CASE
            WHEN pd.total_transactions IS NULL OR pd.total_transactions = 0
            THEN 0
            ELSE (CAST(pd.successful_transactions AS DOUBLE) / CAST(pd.total_transactions AS DOUBLE)) * 100
        END,
        2
    )

 as success_rate_pct,
        


    ROUND(
        CASE
            WHEN pd.total_transactions IS NULL OR pd.total_transactions = 0
            THEN 0
            ELSE (CAST(pd.failed_transactions AS DOUBLE) / CAST(pd.total_transactions AS DOUBLE)) * 100
        END,
        2
    )

 as failure_rate_pct,

        -- Amount metrics
        round(pd.total_volume, 2) as total_volume,
        round(pd.successful_volume, 2) as successful_volume,
        round(pd.avg_transaction_amount, 2) as avg_transaction_amount,
        round(pd.total_fee_amount, 2) as total_fee_amount,
        round(pd.total_net_amount, 2) as total_net_amount,

        -- Effective fee rate
        


    ROUND(
        CASE
            WHEN pd.total_volume IS NULL OR pd.total_volume = 0
            THEN 0
            ELSE (CAST(pd.total_fee_amount AS DOUBLE) / CAST(pd.total_volume AS DOUBLE)) * 100
        END,
        2
    )

 as effective_fee_rate_pct,

        -- Processing speed
        round(pd.avg_processing_time_seconds, 2) as avg_processing_time_seconds,
        round(pd.p95_processing_time_seconds, 2) as p95_processing_time_seconds,
        round(pd.avg_authorization_time_seconds, 2) as avg_authorization_time_seconds,

        -- Risk
        round(pd.avg_risk_score, 2) as avg_risk_score,
        pd.high_risk_transactions,
        


    ROUND(
        CASE
            WHEN pd.total_transactions IS NULL OR pd.total_transactions = 0
            THEN 0
            ELSE (CAST(pd.high_risk_transactions AS DOUBLE) / CAST(pd.total_transactions AS DOUBLE)) * 100
        END,
        2
    )

 as high_risk_rate_pct,

        -- Fee breakdown
        round(pfd.avg_fee_percent, 4) as avg_fee_percent,
        coalesce(pfd.fee_type_count, 0) as fee_type_count

    from provider_daily pd
    left join payment_providers pp on pd.driver_id = pp.driver_id
    left join provider_fee_daily pfd
        on pd.driver_id = pfd.driver_id and pd.payment_date = pfd.fee_date
)

select * from final
  );
