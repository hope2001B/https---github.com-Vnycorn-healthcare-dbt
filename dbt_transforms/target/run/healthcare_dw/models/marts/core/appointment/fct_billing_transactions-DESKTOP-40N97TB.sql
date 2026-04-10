
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_billing_transactions"
  
    as (
      

/*
    Transactions Fact Table

    Financial transactions fact table for all money movements.

    Grain: One row per transaction
    
    Note: Currently only showing payment transactions.
*/

with payments as (
    select * from "food_delivery"."dev_staging"."stg_claims__claims"
    --will add incremental once we have more data and want to optimize
    
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(p.order_item_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as transaction_sk,
        p.order_item_id as transaction_id,
        
        -- Foreign keys
        md5(cast(coalesce(cast(p.order_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as encounter_sk,
        p.order_id,
        md5(cast(coalesce(cast(o.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_sk,
        o.customer_id,
        md5(cast(coalesce(cast(o.restaurant_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as facility_sk,
        o.restaurant_id,
        
        -- Date/Time keys
        date(p.created_at) as transaction_date,
        hour(p.created_at) * 60 + minute(p.created_at) as transaction_time,
        
        -- Transaction type
        'payment' as transaction_type,
        
        -- Transaction details
        -- null::varchar as payment_method,
        -- driver_id as payment_provider,
        null::varchar as payment_status,
        
        -- Amounts
        p.billed_amount as gross_amount,
        p.billed_amount - coalesce(0, 0) - coalesce(0, 0) as billed_amount,
        
        -- Currency
        p.currency,
        
        -- Risk and fraud
        null::numeric,
        
        -- Authorization
        p.authorization_code,
        
        -- Temporal attributes
        p.updated_at,
        
        -- Metadata
        current_timestamp as dbt_updated_at
        
    from payments p
    left join encounters o on p.order_id = o.order_id
)

select * from final
    );
  
  
  