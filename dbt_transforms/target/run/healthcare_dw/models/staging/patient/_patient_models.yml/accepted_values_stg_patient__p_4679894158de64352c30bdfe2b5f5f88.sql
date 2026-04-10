
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."accepted_values_stg_patient__p_4679894158de64352c30bdfe2b5f5f88"
    
      
    ) dbt_internal_test