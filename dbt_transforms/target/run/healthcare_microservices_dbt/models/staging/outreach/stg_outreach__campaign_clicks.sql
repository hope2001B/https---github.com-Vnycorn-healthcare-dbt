
  
  create view "healthcare"."dev_staging"."stg_outreach__campaign_clicks__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_MARKETING"."ad_clicks"
),
renamed as (
    select
        event_id,
        impression_id,
        customer_id          as patient_id,
        creative_id,
        timestamp,
        click_id,
        click_cost,
        landing_page
    from source
)

select * from renamed
  );
