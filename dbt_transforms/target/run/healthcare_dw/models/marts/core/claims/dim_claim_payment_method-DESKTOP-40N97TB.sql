
  
    
    

    create  table
      "food_delivery"."dev_marts"."dim_claim_payment_method__dbt_tmp"
  
    as (
      

/*
    Payment Method Dimension

    patient payment method details with usage and status attributes.

    Grain: One row per payment method
*/

with payment_methods as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_submission_methods"
),

payment_method_types as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_submission_types"
),

patients as (
    select * from "food_delivery"."dev_staging"."stg_patient__patients"
),

payment_usage as (
    select
        null::varchar,
        count(*) as total_transactions,
        sum(billed_amount) as total_amount_processed,
        avg(amount) as avg_transaction_amount,
        min(created_at) as first_used_at,
        max(created_at) as last_used_at,
        sum(case when status = 'completed' then 1 else 0 end) as successful_transactions,
        sum(case when status = 'failed' then 1 else 0 end) as failed_transactions
    from "food_delivery"."dev_staging"."stg_claims__claims"
    where null::varchar is not null
    group by null::varchar
),

final as (
    select
        -- Surrogate key
        md5(cast(coalesce(cast(null::varchar as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as payment_method_sk,

        -- Natural key
        null::varchar,

        -- Foreign keys
        md5(cast(coalesce(cast(pm.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_sk,
        pm.customer_id,

        -- Payment method details
        pm.method_type_id,
        pmt.type_name as method_type_name,
        pm.driver_id,
        pm.card_last_four,
        pm.card_exp_month,
        pm.card_exp_year,
        pm.card_brand,

        -- patient context
        concat(c.first_name, ' ', c.last_name) as patient_name,

        -- Status
        pm.is_active,
        pm.is_default,
        pm.is_verified,

        -- Usage metrics
        coalesce(pu.total_transactions, 0) as total_transactions,
        coalesce(pu.total_amount_processed, 0) as total_amount_processed,
        coalesce(pu.avg_transaction_amount, 0) as avg_transaction_amount,
        coalesce(pu.successful_transactions, 0) as successful_transactions,
        coalesce(pu.failed_transactions, 0) as failed_transactions,
        pu.first_used_at,
        pu.last_used_at,

        -- Success rate
        case
            when coalesce(pu.total_transactions, 0) > 0
            then round(100.0 * pu.successful_transactions / pu.total_transactions, 2)
            else 0
        end as success_rate,

        -- Method type classification
        case
            when pmt.type_name in ('credit_card', 'debit_card') then 'Card'
            when pmt.type_name in ('paypal', 'venmo', 'cash_app') then 'Digital Wallet'
            when pmt.type_name = 'apple_pay' then 'Apple Pay'
            when pmt.type_name = 'google_pay' then 'Google Pay'
            when pmt.type_name = 'bank_transfer' then 'Bank Transfer'
            when pmt.type_name = 'gift_card' then 'Gift Card'
            when pmt.type_name = 'cash' then 'Cash'
            else 'Other'
        end as payment_category,

        -- Expiry status
        case
            when pm.card_exp_year is not null and pm.card_exp_month is not null
                and (pm.card_exp_year < extract(year from current_date)
                    or (pm.card_exp_year = extract(year from current_date)
                        and pm.card_exp_month < extract(month from current_date)))
            then true
            else false
        end as is_expired,

        -- Usage tier
        case
            when coalesce(pu.total_transactions, 0) >= 50 then 'High Usage'
            when coalesce(pu.total_transactions, 0) >= 10 then 'Medium Usage'
            when coalesce(pu.total_transactions, 0) >= 1 then 'Low Usage'
            else 'Never Used'
        end as usage_tier,

        -- Flags
        case when pm.is_active then true else false end as is_method_active,
        case when pm.is_default then true else false end as is_default_method,
        case when pm.is_verified then true else false end as is_method_verified,

        -- Temporal attributes
        pm.created_at,
        pm.updated_at,

        -- Metadata
        current_timestamp as dbt_updated_at

    from payment_methods pm
    left join payment_method_types pmt on pm.method_type_id = pmt.method_type_id
    left join patients c on pm.customer_id = c.customer_id
    left join payment_usage pu on 1=0
)

select * from final
    );
  
  