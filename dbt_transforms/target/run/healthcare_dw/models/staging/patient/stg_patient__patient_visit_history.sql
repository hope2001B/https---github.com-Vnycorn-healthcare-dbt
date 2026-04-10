
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_visit_history__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."customer_browse_history"
  );
