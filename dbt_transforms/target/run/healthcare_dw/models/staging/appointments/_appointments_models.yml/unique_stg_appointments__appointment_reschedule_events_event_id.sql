
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."unique_stg_appointments__appointment_reschedule_events_event_id"
    
      
    ) dbt_internal_test