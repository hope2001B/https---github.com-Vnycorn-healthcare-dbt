
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."not_null_stg_platform__appoint_3954c26e8797371f6f0cae51402142a8"
    
      
    ) dbt_internal_test