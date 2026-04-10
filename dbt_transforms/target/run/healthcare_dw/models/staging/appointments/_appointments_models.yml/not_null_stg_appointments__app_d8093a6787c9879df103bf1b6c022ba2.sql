
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."not_null_stg_appointments__app_d8093a6787c9879df103bf1b6c022ba2"
    
      
    ) dbt_internal_test