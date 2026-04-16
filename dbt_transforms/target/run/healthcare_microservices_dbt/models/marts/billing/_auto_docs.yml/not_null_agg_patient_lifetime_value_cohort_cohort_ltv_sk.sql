
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."not_null_agg_patient_lifetime_value_cohort_cohort_ltv_sk"
    
      
    ) dbt_internal_test