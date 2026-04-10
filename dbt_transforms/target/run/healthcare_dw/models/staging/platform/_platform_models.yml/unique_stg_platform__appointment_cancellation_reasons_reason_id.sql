
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."unique_stg_platform__appointment_cancellation_reasons_reason_id"
    
      
    ) dbt_internal_test