
  
    
    

    create  table
      "food_delivery"."dev_marts"."bridge_appointment_procedures__dbt_tmp"
  
    as (
      

/*
    Encounter Items Bridge Table
    Grain: One row per encounter line item
*/

with encounter_items as (
    select * from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

final as (
    select
        md5(cast(coalesce(cast(oi.order_item_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as encounter_item_sk,
        oi.order_item_id,

        -- Foreign keys (fixed: claim_line_items has no order_id; use customer_id as link)
        md5(cast(coalesce(cast(oi.menu_item_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as procedure_sk,
        oi.menu_item_id,
        oi.cpt_code,
        oi.cpt_description,

        -- Patient / facility / provider from encounters via customer_id
        md5(cast(coalesce(cast(o.patient_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))     as patient_sk,
        o.patient_id,
        o.appointment_id,
        o.customer_id,
        md5(cast(coalesce(cast(o.restaurant_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))  as facility_sk,
        o.restaurant_id,
        md5(cast(coalesce(cast(o.driver_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))      as provider_sk,
        o.driver_id,

        -- Date
        date(oi.created_at) as encounter_date,

        -- Item details
        oi.service_description as item_description,
        oi.place_of_service,
        oi.modifier_code,
        oi.revenue_code,

        -- Metrics
        oi.units_of_service,
        oi.line_billed_amount,                          -- fixed: was billed_amount
        oi.line_patient_paid,                           -- fixed: was total_price
        oi.line_insurance_paid,
        oi.line_allowed_amount,
        oi.line_patient_paid / nullif(oi.units_of_service, 0) as effective_unit_price,

        -- encounter context
        o.status         as encounter_status,
        o.encounter_type,

        -- Metadata
        oi.created_at,
        current_timestamp as dbt_updated_at

    from encounter_items oi
    left join encounters o
        on oi.customer_id = o.customer_id               -- fixed: no order_id in claim_line_items
)

select * from final
    );
  
  