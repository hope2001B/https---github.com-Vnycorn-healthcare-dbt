
  
  create view "healthcare"."dev_staging"."stg_patient__patient_medical_search_history__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_search_history"
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        search_query,
        results_count,
        clicked_result_id,
        event_timestamp,
        search_id,
        search_type,
        filters_json,
        clicked_result_type,
        resulted_in_order,
        order_id             as appointment_id,
        created_at
    from source
)

select * from renamed
  );
