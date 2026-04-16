
  
  create view "healthcare"."dev_staging"."stg_analytics__click_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."click_events"
),
renamed as (
    select
        element_id,
        element_type,
        error_message,
        stack_trace,
        customer_id          as patient_id,
        timestamp,
        click_id,
        session_id,
        element_text,
        page_name,
        x_position,
        y_position
    from source
)

select * from renamed
  );
