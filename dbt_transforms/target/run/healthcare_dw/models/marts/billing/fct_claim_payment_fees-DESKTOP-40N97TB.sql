
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_claim_payment_fees__dbt_tmp"
  
    as (
      

/*
    Payment Processing Fee Fact Table

    Fees charged by payment processors per transaction.

    Grain: One row per payment fee record
*/

with fees as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_processing_fees"
),

payments as (
    select
        order_item_id,
        order_id,
        customer_id,
        billed_amount as payment_amount,
        null::varchar,
        driver_id,
        status as payment_status
    from "food_delivery"."dev_staging"."stg_claims__claims"
),

final as (
    select
        


    MD5(
        COALESCE(CAST(f.fee_id AS VARCHAR), '_NULL_')
    )

 as payment_fee_sk,
        f.fee_id,
        f.order_item_id,
        p.order_id,
        p.customer_id,
        null::varchar,
        null::varchar,

        date(f.created_at) as fee_date,

        -- Fee details
        f.fee_type,
        f.fee_amount,
        f.fee_percent,
        f.base_amount,
        f.currency,
        null::varchar as charged_to,

        -- Payment context
        coalesce(p.payment_amount, 0) as payment_amount,
        p.payment_status,

        -- Derived metrics
        


    CASE
        WHEN f.base_amount IS NULL OR f.base_amount = 0
        THEN 0
        ELSE CAST(f.fee_amount AS DOUBLE) / CAST(f.base_amount AS DOUBLE)
    END

 as effective_fee_rate,

        -- Metadata
        f.created_at,
        current_timestamp as dbt_updated_at

    from fees f
    left join payments p on f.order_item_id = p.order_item_id
)

select * from final
    );
  
  