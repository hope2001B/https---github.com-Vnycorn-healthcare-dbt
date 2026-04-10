
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_patient_copayments__dbt_tmp"
  
    as (
      

/*
    Patient Copayments Fact Table
    Tracks patient payments on claim line items.
    Grain: One row per claim line item
*/

with claim_items as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

final as (
    select
        md5(cast(coalesce(cast(t.order_item_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))  as tip_sk,
        t.order_item_id,
        t.menu_item_id,
        t.cpt_code,

        -- Foreign keys via customer_id
        md5(cast(coalesce(cast(t.customer_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))    as patient_sk,
        t.customer_id,
        md5(cast(coalesce(cast(o.restaurant_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))  as facility_sk,
        o.restaurant_id,
        md5(cast(coalesce(cast(o.driver_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))      as provider_sk,
        o.driver_id,
        o.appointment_id,

        -- Date/Time keys
        date(t.created_at)                              as tip_date,
        hour(t.created_at) * 60 + minute(t.created_at) as tip_time,

        -- Payment details
        t.line_patient_paid                             as copay_amount,
        t.line_billed_amount,
        t.line_insurance_paid,
        t.line_allowed_amount,
        t.line_status,
        t.denial_reason,

        -- fixed: removed all broken cast(null as numeric) as cast(null...) syntax
        cast(null as numeric)                           as tip_percentage,

        -- Copay percentage of billed
        


    CASE
        WHEN t.line_billed_amount IS NULL OR t.line_billed_amount = 0
        THEN 0
        ELSE CAST(t.line_patient_paid AS DOUBLE) / CAST(t.line_billed_amount AS DOUBLE)
    END

 * 100 as copay_pct_of_billed,

        -- Copay tier
        case
            when t.line_patient_paid >= 100 then 'High'
            when t.line_patient_paid >= 50  then 'Medium'
            when t.line_patient_paid >= 20  then 'Low'
            when t.line_patient_paid > 0    then 'Minimal'
            else 'None'
        end as copay_amount_tier,

        -- encounter context
        o.total_amount      as encounter_total,
        o.adjustment_amount as encounter_subtotal,
        o.encounter_type,
        o.channel,

        -- Flags
        case when t.line_patient_paid > 0    then true else false end as has_copay,
        case when t.line_status = 'paid'     then true else false end as is_completed,
        case when t.denial_reason is not null then true else false end as is_denied,

        -- Temporal
        t.created_at,
        t.updated_at,
        current_timestamp as dbt_updated_at

    from claim_items t
    left join encounters o
        on t.customer_id = o.customer_id               -- fixed: no order_id/driver_id in claim_line_items
)

select * from final
    );
  
  