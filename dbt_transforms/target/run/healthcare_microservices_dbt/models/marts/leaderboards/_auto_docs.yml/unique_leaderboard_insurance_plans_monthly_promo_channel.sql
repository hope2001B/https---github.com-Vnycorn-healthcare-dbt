
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."unique_leaderboard_insurance_plans_monthly_promo_channel"
    
      
    ) dbt_internal_test