
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."not_null_leaderboard_procedures_monthly_menu_item_id"
    
      
    ) dbt_internal_test