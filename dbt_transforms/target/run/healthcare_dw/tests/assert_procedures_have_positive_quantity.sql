
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."assert_procedures_have_positive_quantity"
    
      
    ) dbt_internal_test