
  
  create view "healthcare"."dev_staging"."stg_patient__patient_visit_history__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_browse_history"
  );
