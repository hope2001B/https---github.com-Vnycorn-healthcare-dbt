
  
    
    

    create  table
      "food_delivery"."dev_marts"."fct_campaign_conversions__dbt_tmp"
  
    as (
      

/*
    Ad Conversions Fact

    Records every attributed ad conversion (encounter placement, signup, etc.).

    Grain: One row per conversion event
*/

with conversions as (
    select * from "food_delivery"."dev_staging"."stg_outreach__campaign_conversions"
),

clicks as (
    select
        click_id,
        impression_id,
        creative_id,
        click_cost,
        landing_page,
        timestamp as clicked_at
    from "food_delivery"."dev_staging"."stg_outreach__campaign_clicks"
),

encounters as (
    select
        order_id,
        total_amount,
        null::numeric,
        discount_amount,
        status as status
    from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

final as (
    select
        md5(cast(coalesce(cast(cv.conversion_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as conversion_sk,

        cv.conversion_id,
        cv.click_id,
        cv.customer_id,
        cv.order_id,
        cv.conversion_type,
        cv.attributed_to_campaign as campaign_id,

        -- Value
        coalesce(cv.conversion_value, 0) as conversion_value,
        coalesce(o.total_amount, 0) as encounter_total_amount,
        coalesce(o.discount_amount, 0) as encounter_discount_amount,

        -- Click context
        cl.creative_id,
        cl.impression_id,
        coalesce(cl.click_cost, 0) as click_cost,
        cl.landing_page,

        -- encounter status
        o.status,
        case when o.status = 'completed' then true else false end as is_successful_encounter,

        -- Time to convert
        datediff('second', cl.clicked_at, cv.timestamp) as time_to_convert_seconds,
        datediff('minute', cl.clicked_at, cv.timestamp) as time_to_convert_minutes,

        -- Date dimensions
        date(cv.timestamp) as conversion_date,
        hour(cv.timestamp) as conversion_hour,

        -- Metadata
        cv.timestamp as converted_at,
        current_timestamp as dbt_updated_at

    from conversions cv
    left join clicks cl on cv.click_id = cl.click_id
    left join encounters o on cv.order_id = o.order_id
)

select * from final
    );
  
  