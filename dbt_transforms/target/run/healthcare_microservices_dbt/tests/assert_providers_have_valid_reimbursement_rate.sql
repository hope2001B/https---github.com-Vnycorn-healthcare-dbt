
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."assert_providers_have_valid_reimbursement_rate"
    
      
    ) dbt_internal_test