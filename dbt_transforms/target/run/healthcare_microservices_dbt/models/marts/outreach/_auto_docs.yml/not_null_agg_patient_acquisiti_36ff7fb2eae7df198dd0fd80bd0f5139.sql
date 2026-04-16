
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."not_null_agg_patient_acquisiti_36ff7fb2eae7df198dd0fd80bd0f5139"
    
      
    ) dbt_internal_test