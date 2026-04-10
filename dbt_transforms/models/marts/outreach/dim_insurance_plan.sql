{{
    config(
        materialized='table',
        unique_key='insurance_plan_sk',
        tags=['marts', 'marketing', 'dimensions', 'insurance_plan']
    )
}}

/*
    insurance_plan Dimension

    Comprehensive insurance_plan dimension combining promo codes and discount definitions.

    Grain: One row per promo code
*/

with insurance_plan_codes as (
    select * from {{ ref('stg_insurance_plans__plan_codes') }}
),

discounts as (
    select * from {{ ref('stg_insurance_plans__coverage_discounts') }}
),

promo_usage as (
    select
        promo_code_id,
        count(*) as total_redemptions,
        count(distinct customer_id) as unique_patients,
        sum(discount_amount) as total_discount_value,
        avg(discount_amount) as avg_discount_per_use
    from {{ ref('stg_insurance_plans__plan_code_usage') }}
    group by promo_code_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pc.promo_code_id']) }} as insurance_plan_sk,

        pc.promo_code_id,
        pc.code as insurance_plan_code,
        d.name as discount_name,
        cast(null as varchar) as discount_type_id,
        d.value as discount_value,
        d.min_order_amount,
        d.max_discount,

        -- Status
        pc.is_active,
        d.is_active as discount_is_active,

        -- Usage limits
        pc.usage_limit,
        pc.times_used,
        pc.per_user_limit,
        pc.usage_limit - pc.times_used as remaining_uses,
        {{ safe_divide_pct('pc.times_used', 'pc.usage_limit') }} as usage_rate_pct,

        -- Actual usage metrics
        coalesce(pu.total_redemptions, 0) as total_redemptions,
        coalesce(pu.unique_patients, 0) as unique_patients,
        coalesce(pu.total_discount_value, 0) as total_discount_value,
        coalesce(pu.avg_discount_per_use, 0) as avg_discount_per_use,

        -- Dates
        pc.start_date,
        pc.end_date,
        case
            when pc.end_date is not null and pc.end_date < current_date then 'expired'
            when pc.is_active then 'active'
            else 'inactive'
        end as insurance_plan_status,

        pc.created_at,
        current_timestamp as dbt_updated_at

    from insurance_plan_codes pc
    left join discounts d on pc.discount_id = d.discount_id
    left join promo_usage pu on pc.promo_code_id = pu.promo_code_id
)

select * from final


