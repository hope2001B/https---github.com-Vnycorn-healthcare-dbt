
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."not_null_stg_platform__appoint_ce9102835781b048c694781881e59ae5"
    
      
    ) dbt_internal_test