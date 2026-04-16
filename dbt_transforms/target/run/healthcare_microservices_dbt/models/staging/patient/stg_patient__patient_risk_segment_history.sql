
  
  create view "healthcare"."dev_staging"."stg_patient__patient_risk_segment_history__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_segment_history"
  );
