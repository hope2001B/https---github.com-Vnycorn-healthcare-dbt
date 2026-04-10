
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_care_program_transactions__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."customer_loyalty_transactions"
  );
