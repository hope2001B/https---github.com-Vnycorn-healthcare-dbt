
  
  create view "food_delivery"."dev_intermediate"."int_claims__fee_analysis__dbt_tmp" as (
    

/*
    Payment Processing Fee Analysis

    Analyzes payment processing fees at the transaction level, including
    fee types, rates, and cost allocation. Supports optimization of
    payment routing to minimize processing costs.

    Grain: One row per payment fee record
    Primary key: fee_id
*/

with payment_fees as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_processing_fees"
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

final as (
    select
        -- Fee identifiers
        pf.fee_id,
        


    MD5(
        COALESCE(CAST(pf.fee_id AS VARCHAR), '_NULL_')
    )

 as fee_analysis_key,
        pf.order_item_id,

        -- Fee details
        pf.fee_type,
        pf.fee_amount,
        pf.fee_percent,
        pf.base_amount,
        pf.currency,
        null::varchar as charged_to,
        pf.is_refundable,

        -- Payment context
        p.billed_amount as payment_amount,
        null::varchar as payment_status,
        p.customer_id,
        p.order_id,

        -- Method context
        null::varchar,
        pm.method_type_id as payment_method_type_id,
        pm.card_brand as payment_method_brand,

        -- Provider context
        null::varchar,
        pp.provider_name,

        -- Fee as percentage of payment
        


    ROUND(
        CASE
            WHEN p.billed_amount IS NULL OR p.billed_amount = 0
            THEN 0
            ELSE (CAST(pf.fee_amount AS DOUBLE) / CAST(p.billed_amount AS DOUBLE)) * 100
        END,
        2
    )

 as fee_pct_of_payment,

        -- Fee tier
        case
            when pf.fee_amount < 0.50 then 'micro'
            when pf.fee_amount < 1.00 then 'small'
            when pf.fee_amount < 2.50 then 'medium'
            when pf.fee_amount < 5.00 then 'large'
            else 'very_large'
        end as fee_amount_tier,

        -- Fee rate tier
        case
            when pf.fee_percent is null then 'flat_fee'
            when pf.fee_percent < 1.5 then 'low_rate'
            when pf.fee_percent < 2.5 then 'standard_rate'
            when pf.fee_percent < 3.5 then 'premium_rate'
            else 'high_rate'
        end as fee_rate_tier,

        -- Cost allocation
        case
            when null = 'merchant' then 'merchant_cost'
            when null = 'platform' then 'platform_cost'
            when null = 'patient' then 'patient_cost'
            else 'other'
        end as cost_center,

        -- Date dimensions
        date(pf.created_at) as fee_date,
        pf.created_at

    from payment_fees pf
    left join payments p on pf.order_item_id = p.order_item_id
    left join payment_methods pm on 1=0
    left join payment_providers pp on 1=0
)

select * from final
  );
