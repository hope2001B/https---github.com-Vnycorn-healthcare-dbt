
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."unique_leaderboard_specialties_monthly_specialty_type"
    
      
    ) dbt_internal_test