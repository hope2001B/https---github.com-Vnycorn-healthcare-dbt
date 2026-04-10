
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."not_null_stg_platform__appoint_13b91dca00a79b3f713aa5a9c1e9a1de"
    
      
    ) dbt_internal_test