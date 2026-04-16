
  
  create view "healthcare"."dev_staging"."stg_analytics__search_queries__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."search_queries"
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        search_type,
        results_count,
        timestamp,
        query_id,
        query_text,
        clicked_result_position
    from source
)

select * from renamed
  );
