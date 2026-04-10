
  
  create view "food_delivery"."dev_intermediate"."int_claims__failure_analysis__dbt_tmp" as (
    

/*
    Payment Failure Analysis

    Analyzes payment failures by joining failed payment records with method,
    provider, and patient context. Identifies failure patterns to improve
    payment success rates and reduce cart abandonment.

    Grain: One row per failed payment
    Primary key: order_item_id
*/

with payments as (
    select * from "food_delivery"."dev_staging"."stg_claims__claims"
),

payment_methods as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_submission_methods"
),

payment_providers as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_provider_assignments"
),

payment_failures as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_processing_failures"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

-- Count previous failures per patient
patient_failure_history as (
    select
        p.customer_id,
        p.order_item_id,
        count(*) over (
            partition by p.customer_id
            order by p.created_at
            rows between unbounded preceding and 1 preceding
        ) as previous_failures
    from payments p
    where null::varchar = 'failed'
),

final as (
    select
        -- Payment identifiers
        p.order_item_id,
        p.payment_uuid,
        


    MD5(
        COALESCE(CAST(p.order_item_id AS VARCHAR), '_NULL_')
    )

 as failure_key,
        p.order_id,
        p.customer_id,

        -- Payment method context
        null::varchar,
        pm.method_type_id as payment_method_type_id,
        pm.card_brand as payment_method_brand,

        -- Provider context
        null::varchar,
        pp.provider_name,

        -- Failure details
        pf.failure_reason,
        pf.failure_code,
        pf.is_retryable,

        -- Amount context
        p.billed_amount,
        p.currency,
        o.total_amount as encounter_total_amount,

        -- Risk context
        null::numeric,
        p.is_3ds_verified,

        case
            when null::numeric >= 80 then 'critical'
            when null::numeric >= 60 then 'high'
            when null::numeric >= 40 then 'medium'
            else 'low'
        end as risk_tier_at_failure,

        -- Processing timeline
        p.initiated_at,
        p.failed_at,

        case
            when p.failed_at is not null and p.initiated_at is not null
            then date_diff('second', p.initiated_at, p.failed_at)
            else null
        end as time_to_failure_seconds,

        -- patient failure history
        coalesce(cfh.previous_failures, 0) as patient_previous_failures,

        case
            when coalesce(cfh.previous_failures, 0) = 0 then 'first_failure'
            when cfh.previous_failures between 1 and 2 then 'occasional'
            when cfh.previous_failures between 3 and 5 then 'frequent'
            else 'chronic'
        end as failure_frequency_tier,

        -- encounter impact
        o.status as status,
        case when o.status = 'cancelled' then true else false end as resulted_in_cancellation,

        -- Date dimensions
        date(p.failed_at) as failure_date,
        extract(hour from p.failed_at) as failure_hour,
        dayofweek(p.failed_at) as failure_day_of_week

    from payments p
    left join payment_methods pm on 1=0
    left join payment_providers pp on 1=0
    left join payment_failures pf on p.order_item_id = pf.order_item_id
    left join encounters o on p.order_id = o.order_id
    left join patient_failure_history cfh on p.order_item_id = cfh.order_item_id
    where null::varchar = 'failed'
)

select * from final
  );
