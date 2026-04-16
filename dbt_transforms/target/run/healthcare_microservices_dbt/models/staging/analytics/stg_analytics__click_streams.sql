
  
  create view "healthcare"."dev_staging"."stg_analytics__click_streams__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."click_streams"
),
renamed as (
    select
        stream_id,
        session_id,
        customer_id          as patient_id,
        click_sequence,
        total_clicks,
        session_duration_seconds,
        converted,
        created_at
    from source
)

select * from renamed
  );
