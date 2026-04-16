
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."not_null_leaderboard_outreach_campaigns_monthly_campaign_id"
    
      
    ) dbt_internal_test