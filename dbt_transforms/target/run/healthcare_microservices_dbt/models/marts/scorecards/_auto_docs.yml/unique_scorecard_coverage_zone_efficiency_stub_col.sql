
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."unique_scorecard_coverage_zone_efficiency_stub_col"
    
      
    ) dbt_internal_test