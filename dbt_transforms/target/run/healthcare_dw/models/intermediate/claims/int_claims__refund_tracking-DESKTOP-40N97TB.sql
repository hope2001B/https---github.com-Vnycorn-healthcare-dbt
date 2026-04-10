
  
  create view "food_delivery"."dev_intermediate"."int_claims__refund_tracking__dbt_tmp" as (
    

/*
    Refund Tracking and Reconciliation

    Enriches refund records with original payment, encounter, and patient
    context. Tracks refund processing timelines, amounts relative to
    original payments, and refund patterns.

    Grain: One row per refund
    Primary key: refund_id
*/

with refunds as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_refunds"
),

payments as (
    select * from "food_delivery"."dev_staging"."stg_claims__claims"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

refund_reasons as (
    select * from "food_delivery"."dev_staging"."stg_claims__refund_reasons"
),

final as (
    select
        -- Refund identifiers
        r.refund_id,
        


    MD5(
        COALESCE(CAST(r.refund_id AS VARCHAR), '_NULL_')
    )

 as refund_key,
        r.order_item_id,
        r.order_id,
        r.customer_id,

        -- Refund details
        r.amount as amount,
        r.currency,
        r.status as refund_status,
        r.refund_type,
        r.initiated_by,

        -- Original payment context
        p.billed_amount as original_payment_amount,
        null::varchar,
        null::varchar,
        null::varchar as original_payment_status,

        -- Refund as percentage of original payment
        


    ROUND(
        CASE
            WHEN p.billed_amount IS NULL OR p.billed_amount = 0
            THEN 0
            ELSE (CAST(r.billed_amount AS DOUBLE) / CAST(p.billed_amount AS DOUBLE)) * 100
        END,
        2
    )

 as refund_pct_of_payment,

        -- Refund type classification
        case
            when 


    CASE
        WHEN p.billed_amount IS NULL OR p.billed_amount = 0
        THEN 0
        ELSE CAST(r.amount AS DOUBLE) / CAST(p.billed_amount AS DOUBLE)
    END

 >= 0.99 then 'full_refund'
            when 


    CASE
        WHEN p.billed_amount IS NULL OR p.billed_amount = 0
        THEN 0
        ELSE CAST(r.amount AS DOUBLE) / CAST(p.billed_amount AS DOUBLE)
    END

 >= 0.50 then 'major_partial_refund'
            else 'minor_partial_refund'
        end as refund_size_tier,

        -- encounter context
        o.total_amount as encounter_total_amount,
        null::numeric as encounter_subtotal,
        o.status as status,
        o.restaurant_id,

        -- Processing timeline
        r.requested_at,
        r.processed_at,
        r.completed_at,

        -- Processing time
        case
            when r.processed_at is not null and r.requested_at is not null
            then date_diff('minute', r.requested_at, r.processed_at)
            else null
        end as processing_time_minutes,

        case
            when r.completed_at is not null and r.requested_at is not null
            then date_diff('minute', r.requested_at, r.completed_at)
            else null
        end as total_refund_time_minutes,

        -- Time from original payment to refund request
        case
            when r.requested_at is not null and p.completed_at is not null
            then date_diff('hour', p.completed_at, r.requested_at)
            else null
        end as hours_from_payment_to_refund_request,

        -- Processing speed tier
        case
            when r.completed_at is null then 'pending'
            when date_diff('hour', r.requested_at, r.completed_at) <= 1 then 'instant'
            when date_diff('hour', r.requested_at, r.completed_at) <= 24 then 'same_day'
            when date_diff('hour', r.requested_at, r.completed_at) <= 72 then 'standard'
            else 'delayed'
        end as processing_speed_tier,

        -- Status flags
        case when r.status = 'completed' then true else false end as is_completed,

        -- Date dimensions
        date(r.requested_at) as refund_request_date,
        date(r.completed_at) as refund_completion_date,

        r.created_at

    from refunds r
    left join payments p on r.order_item_id = p.order_item_id
    left join encounters o on r.order_id = o.order_id
)

select * from final
  );
