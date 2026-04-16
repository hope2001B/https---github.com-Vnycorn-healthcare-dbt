
  
  create view "healthcare"."dev_staging"."stg_analytics__search_results__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."search_results"
),
renamed as (
    select
        result_id,
        query_id,
        restaurant_id        as facility_id,
        position,
        relevance_score,
        was_clicked,
        created_at
    from source
)

select * from renamed
  );
