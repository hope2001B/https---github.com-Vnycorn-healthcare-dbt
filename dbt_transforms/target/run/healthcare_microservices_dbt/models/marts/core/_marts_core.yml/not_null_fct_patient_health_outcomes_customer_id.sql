
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."not_null_fct_patient_health_outcomes_customer_id"
    
      
    ) dbt_internal_test