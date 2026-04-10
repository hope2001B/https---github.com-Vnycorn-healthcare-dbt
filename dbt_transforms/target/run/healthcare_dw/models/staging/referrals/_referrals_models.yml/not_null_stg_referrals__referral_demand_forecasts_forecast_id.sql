
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "food_delivery"."dev_test_results"."not_null_stg_referrals__referral_demand_forecasts_forecast_id"
    
      
    ) dbt_internal_test