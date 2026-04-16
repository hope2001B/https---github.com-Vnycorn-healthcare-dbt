
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
        select *
        from "healthcare"."dev_test_results"."unique_agg_patient_acquisition_4d6b327a791d74063927d8db9967b446"
    
      
    ) dbt_internal_test