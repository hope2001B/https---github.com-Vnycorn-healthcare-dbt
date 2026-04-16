
  
  create view "healthcare"."dev_staging"."stg_patient__patient_care_program_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_loyalty_hist"
  );
