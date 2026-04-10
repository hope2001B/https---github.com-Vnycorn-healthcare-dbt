
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."not_null_stg_platform__appoint_90bc4c36b8e5663b6e6abda7b961c214"
    
      
    ) dbt_internal_test