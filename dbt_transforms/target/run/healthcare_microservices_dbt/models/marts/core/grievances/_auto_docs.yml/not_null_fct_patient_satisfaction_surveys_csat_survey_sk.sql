
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."not_null_fct_patient_satisfaction_surveys_csat_survey_sk"
    
      
    ) dbt_internal_test