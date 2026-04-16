
  
    
    

    create  table
      "healthcare"."dev_marts"."fct_appointments__dbt_tmp"
  
    as (
      

/*
    encounters Fact Table

    Central fact table for all patient encounters with comprehensive metrics.

    Grain: One row per encounter
*/

with encounters as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointments"
),

encounter_items as (
    select * from "healthcare"."dev_staging"."stg_claims__claim_line_items"
),

encounter_status as (
    select * from "healthcare"."dev_staging"."stg_appointments__appointment_status_events"
),

payments as (
    select * from "healthcare"."dev_staging"."stg_claims__claims"
),

encounter_aggregates as (
    select
        patient_id,                                -- best available grouping key linking to appointments
        count(*) as item_count,
        sum(units_of_service) as total_quantity,
        sum(line_billed_amount) as items_subtotal   -- fixed: total_price → line_billed_amount
    from encounter_items
    group by patient_id
),

encounter_status_metrics as (
    select
        appointment_id,
        min(case when new_status = 'scheduled'  then event_timestamp end) as scheduled_at,
        min(case when new_status = 'confirmed'  then event_timestamp end) as confirmed_at,
        min(case when new_status = 'preparing'  then event_timestamp end) as preparing_at,
        min(case when new_status = 'ready'      then event_timestamp end) as ready_at,
        min(case when new_status = 'picked_up'  then event_timestamp end) as picked_up_at,
        min(case when new_status = 'completed'  then event_timestamp end) as completed_at,
        min(case when new_status = 'cancelled'  then event_timestamp end) as cancelled_at
    from encounter_status
    group by appointment_id
),

final as (
    select
        -- Primary key
        md5(cast(coalesce(cast(o.appointment_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as encounter_sk,
        o.appointment_id,
        o.appointment_id,

        -- Foreign keys
        md5(cast(coalesce(cast(o.patient_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as patient_sk,
        o.patient_id,
        o.patient_id,
        md5(cast(coalesce(cast(o.facility_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as facility_sk,
        o.facility_id,
        md5(cast(coalesce(cast(o.provider_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as provider_sk,
        o.provider_id,

        -- Date/Time keys
        date(o.appointment_at) as encounter_date,
        hour(o.appointment_at) * 60 + minute(o.appointment_at) as encounter_time,

        -- encounter attributes
        o.encounter_number,
        o.encounter_type,
        o.appointment_type,
        o.channel as encounter_channel,
        o.status as encounter_status,
        o.appointment_status,
        o.platform,

        -- Amounts
        o.adjustment_amount as subtotal_amount,
        o.total_amount,
        o.discount_amount,
        cast(null as numeric) as tip_amount,
        cast(null as numeric) as service_fee_amount,
        cast(null as numeric) as tax_amount,
        0 as small_encounter_fee,

        -- Aggregated line item metrics
        oa.item_count,
        oa.total_quantity,
        oa.items_subtotal,

        -- Calculated metrics
        o.total_amount - coalesce(o.discount_amount, 0) as net_revenue,

        -- Timing metrics
        os.scheduled_at,
        os.confirmed_at,
        os.preparing_at,
        os.ready_at,
        os.picked_up_at,
        os.completed_at,
        os.cancelled_at,

        datediff('minute', os.scheduled_at, os.confirmed_at)   as time_to_confirm_minutes,
        datediff('minute', os.confirmed_at, os.ready_at)       as intake_time_minutes,
        datediff('minute', os.ready_at, os.picked_up_at)       as wait_time_minutes,
        datediff('minute', os.picked_up_at, os.completed_at)   as transit_time_minutes,
        datediff('minute', os.scheduled_at, os.completed_at)   as total_fulfillment_time_minutes,

        -- Duration fields from source
        o.estimated_duration_minutes,
        o.actual_duration_minutes,
        o.distance_miles,

        -- Flags
        case when o.discount_amount > 0 then true else false end as insurance_plan_applied,
        o.no_show_flag,
        o.is_scheduled,

        -- Scheduling
        o.scheduled_for,
        o.cancelled_by,
        o.cancelled_at,

        -- Financial reference
        o.insurance_plan_code,

        -- Temporal attributes
        o.appointment_at,
        o.created_at,
        o.updated_at,

        -- Metadata
        current_timestamp as dbt_updated_at

    from encounters o
    left join encounter_aggregates oa
        on o.patient_id = oa.patient_id           -- fixed: no shared order key; joining on patient_id
    left join encounter_status_metrics os
        on o.appointment_id = os.appointment_id                 -- fixed: join on appointment_id (exists in both)
    left join payments p
        on o.appointment_id = p.claim_id
)

select * from final
    );
  
  