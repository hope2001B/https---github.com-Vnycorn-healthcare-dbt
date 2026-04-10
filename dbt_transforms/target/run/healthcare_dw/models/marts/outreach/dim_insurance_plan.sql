
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_insurance_plan__dbt_tmp"
  
    as (
      

/*
    insurance_plan Dimension

    Comprehensive insurance_plan dimension combining promo codes and discount definitions.

    Grain: One row per promo code
*/

with insurance_plan_codes as (
    select * from "food_delivery"."dev_staging"."stg_insurance_plans__plan_codes"
),

discounts as (
    select * from "food_delivery"."dev_staging"."stg_insurance_plans__coverage_discounts"
),

promo_usage as (
    select
        promo_code_id,
        count(*) as total_redemptions,
        count(distinct customer_id) as unique_patients,
        sum(discount_amount) as total_discount_value,
        avg(discount_amount) as avg_discount_per_use
    from "food_delivery"."dev_staging"."stg_insurance_plans__plan_code_usage"
    group by promo_code_id
),

final as (
    select
        md5(cast(coalesce(cast(pc.promo_code_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as insurance_plan_sk,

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
        


    ROUND(
        CASE
            WHEN pc.usage_limit IS NULL OR pc.usage_limit = 0
            THEN 0
            ELSE (CAST(pc.times_used AS DOUBLE) / CAST(pc.usage_limit AS DOUBLE)) * 100
        END,
        2
    )

 as usage_rate_pct,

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
    );
  
  