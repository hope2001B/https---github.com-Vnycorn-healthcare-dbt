
  
  create view "healthcare"."dev_staging"."stg_analytics__page_views__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."page_views"
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        page_name,
        referrer_url,
        timestamp,
        view_id,
        page_url,
        time_on_page_seconds,
        scroll_depth_percent
    from source
)

select * from renamed
  );
